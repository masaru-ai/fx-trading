#include <Trade/Trade.mqh>
CTrade trade;

input double RiskPercent = 0.25;
input ulong MagicNumber = 2026060305;

input int TokyoStartHour = 3;
input int TokyoEndHour = 9;
input int TradeStartHour = 9;
input int TradeEndHour = 18;

input int ATRPeriod = 14;
input double ATR_SL_Multiplier = 1.25;
input double RR = 2.7;

input int EMAFilterPeriod = 200;

input int MaxSpreadPoints = 30;
input double MinRangePips = 10.0;
input double MaxRangePips = 40.0;
input bool OneTradePerDay = true;

// ATRフィルター追加
input int ATRAveragePeriod = 70;

int atrHandle;
int emaHandle;

datetime lastBarTime = 0;

int OnInit()
{
   trade.SetExpertMagicNumber(MagicNumber);

   atrHandle = iATR(_Symbol, PERIOD_M15, ATRPeriod);
   emaHandle = iMA(_Symbol, PERIOD_M15, EMAFilterPeriod, 0, MODE_EMA, PRICE_CLOSE);

   if(atrHandle == INVALID_HANDLE || emaHandle == INVALID_HANDLE)
   {
      Print("Indicator handle error");
      return INIT_FAILED;
   }

   Print("Kourin EA v05 ATR Filter Start");
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   IndicatorRelease(atrHandle);
   IndicatorRelease(emaHandle);
}

void OnTick()
{
   if(_Period != PERIOD_M15) return;
   if(!IsNewBar()) return;
   if(!SpreadOK()) return;
   if(!IsTradingWindow()) return;
   if(HasOpenPosition()) return;
   if(OneTradePerDay && HasTradedToday()) return;

   double atr[100];
   double ema[3];

   if(CopyBuffer(atrHandle,0,0,100,atr)<=0) return;
   if(CopyBuffer(emaHandle,0,0,3,ema)<=0) return;

   // ATR平均計算
   double atrAverage = 0.0;
   for(int i=1;i<=ATRAveragePeriod;i++)
      atrAverage += atr[i];

   atrAverage /= ATRAveragePeriod;

   // ATRフィルター
   if(atr[1] < atrAverage)
      return;

   double rangeHigh, rangeLow;

   if(!GetTokyoRange(rangeHigh,rangeLow))
      return;

   double point = SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   double rangePips = (rangeHigh-rangeLow)/point/10.0;

   if(rangePips < MinRangePips) return;
   if(rangePips > MaxRangePips) return;

   double ask = SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol,SYMBOL_BID);

   double close1 = iClose(_Symbol,PERIOD_M15,1);

   bool buyFilter = close1 > ema[1];
   bool sellFilter = close1 < ema[1];

   if(ask > rangeHigh && buyFilter)
   {
      double sl = ask - atr[1]*ATR_SL_Multiplier;
      double risk = ask-sl;
      double tp = ask + risk*RR;

      double lot = CalculateLot(risk);

      if(lot>0)
         trade.Buy(lot,_Symbol,ask,sl,tp,"Kourin v05 Buy");
   }

   if(bid < rangeLow && sellFilter)
   {
      double sl = bid + atr[1]*ATR_SL_Multiplier;
      double risk = sl-bid;
      double tp = bid - risk*RR;

      double lot = CalculateLot(risk);

      if(lot>0)
         trade.Sell(lot,_Symbol,bid,sl,tp,"Kourin v05 Sell");
   }
}
bool IsNewBar()
{
   datetime current = iTime(_Symbol, PERIOD_M15, 0);
   if(current != lastBarTime)
   {
      lastBarTime = current;
      return true;
   }
   return false;
}

datetime TodayStart()
{
   MqlDateTime t;
   TimeToStruct(TimeCurrent(), t);
   t.hour = 0;
   t.min = 0;
   t.sec = 0;
   return StructToTime(t);
}

bool IsTradingWindow()
{
   MqlDateTime t;
   TimeToStruct(TimeCurrent(), t);
   return t.hour >= TradeStartHour && t.hour < TradeEndHour;
}

bool SpreadOK()
{
   int spread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   return spread <= MaxSpreadPoints;
}

bool GetTokyoRange(double &rangeHigh, double &rangeLow)
{
   datetime dayStart = TodayStart();
   datetime startTime = dayStart + TokyoStartHour * 3600;
   datetime endTime = dayStart + TokyoEndHour * 3600;

   if(TimeCurrent() <= endTime) return false;

   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_M15, startTime, endTime, rates);
   if(copied <= 0) return false;

   rangeHigh = rates[0].high;
   rangeLow = rates[0].low;

   for(int i = 1; i < copied; i++)
   {
      if(rates[i].high > rangeHigh) rangeHigh = rates[i].high;
      if(rates[i].low < rangeLow) rangeLow = rates[i].low;
   }

   return rangeHigh > rangeLow;
}

bool HasOpenPosition()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);

      if(PositionSelectByTicket(ticket))
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == MagicNumber)
            return true;
      }
   }

   return false;
}

bool HasTradedToday()
{
   datetime dayStart = TodayStart();
   datetime now = TimeCurrent();

   if(!HistorySelect(dayStart, now)) return false;

   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
   {
      ulong deal = HistoryDealGetTicket(i);
      if(deal == 0) continue;

      if(HistoryDealGetString(deal, DEAL_SYMBOL) != _Symbol) continue;
      if((ulong)HistoryDealGetInteger(deal, DEAL_MAGIC) != MagicNumber) continue;

      if(HistoryDealGetInteger(deal, DEAL_ENTRY) == DEAL_ENTRY_IN)
         return true;
   }

   return false;
}

double CalculateLot(double riskPrice)
{
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = balance * RiskPercent / 100.0;

   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);

   if(tickSize <= 0 || tickValue <= 0 || riskPrice <= 0)
      return 0.0;

   double riskPerLot = riskPrice / tickSize * tickValue;

   if(riskPerLot <= 0)
      return 0.0;

   double lot = riskMoney / riskPerLot;

   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   lot = MathFloor(lot / lotStep) * lotStep;

   if(lot < minLot) lot = minLot;
   if(lot > maxLot) lot = maxLot;

   return NormalizeDouble(lot, 2);
}