//+------------------------------------------------------------------+
//| Kourin_FX_DayTrade_M15_v01.mq5                                   |
//| USDJPY M15 DayTrade EA — 検証用 v01（ChatGPT設計ベース）          |
//+------------------------------------------------------------------+
#property copyright "Kourin / workspace fx-trading"
#property version   "1.00"
#property description "USDJPY M15 trend + MA + RSI + breakout. Risk % lot."

#include <Trade/Trade.mqh>

CTrade trade;

// ===== 基本設定 =====
input double RiskPercent       = 1.0;   // 1回の損失許容率 %
input int    FastMAPeriod      = 20;
input int    SlowMAPeriod      = 75;
input int    TrendMAPeriodH1   = 50;
input int    RSIPeriod         = 14;
input double RSI_Buy_Level     = 50.0;
input double RSI_Sell_Level    = 50.0;
input int    BreakoutBars      = 10;
input double RR                = 1.5;   // 利確 = 損切り幅 × RR
input int    MaxSpreadPoints   = 25;
input int    StartHour         = 9;
input int    EndHour           = 24;    // 24 = 9時〜23時台まで
input ulong  MagicNumber       = 20260524;

int fastMAHandle;
int slowMAHandle;
int trendMAH1Handle;
int rsiHandle;

//+------------------------------------------------------------------+
int OnInit()
{
   trade.SetExpertMagicNumber(MagicNumber);

   fastMAHandle    = iMA(_Symbol, PERIOD_M15, FastMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   slowMAHandle    = iMA(_Symbol, PERIOD_M15, SlowMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   trendMAH1Handle = iMA(_Symbol, PERIOD_H1, TrendMAPeriodH1, 0, MODE_EMA, PRICE_CLOSE);
   rsiHandle       = iRSI(_Symbol, PERIOD_M15, RSIPeriod, PRICE_CLOSE);

   if(fastMAHandle == INVALID_HANDLE ||
      slowMAHandle == INVALID_HANDLE ||
      trendMAH1Handle == INVALID_HANDLE ||
      rsiHandle == INVALID_HANDLE)
   {
      Print("インジケータ作成エラー");
      return INIT_FAILED;
   }
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(fastMAHandle);
   IndicatorRelease(slowMAHandle);
   IndicatorRelease(trendMAH1Handle);
   IndicatorRelease(rsiHandle);
}

//+------------------------------------------------------------------+
void OnTick()
{
   if(_Period != PERIOD_M15)
      return;
   if(!IsNewBar())
      return;
   if(!IsTradingTime())
      return;
   if(HasOpenPosition())
      return;
   if(!SpreadOK())
      return;

   double fastMA[3], slowMA[3], trendMAH1[3], rsi[3];
   if(CopyBuffer(fastMAHandle, 0, 0, 3, fastMA) < 3) return;
   if(CopyBuffer(slowMAHandle, 0, 0, 3, slowMA) < 3) return;
   if(CopyBuffer(trendMAH1Handle, 0, 0, 3, trendMAH1) < 3) return;
   if(CopyBuffer(rsiHandle, 0, 0, 3, rsi) < 3) return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   double recentHigh = GetRecentHigh(BreakoutBars);
   double recentLow  = GetRecentLow(BreakoutBars);

   bool h1Up   = trendMAH1[1] > trendMAH1[2];
   bool h1Down = trendMAH1[1] < trendMAH1[2];

   bool buySignal =
      h1Up &&
      fastMA[1] > slowMA[1] &&
      rsi[1] >= RSI_Buy_Level &&
      ask > recentHigh;

   bool sellSignal =
      h1Down &&
      fastMA[1] < slowMA[1] &&
      rsi[1] <= RSI_Sell_Level &&
      bid < recentLow;

   if(buySignal)
   {
      double sl = recentLow;
      double risk = ask - sl;
      if(risk <= 0) return;
      double tp = ask + risk * RR;
      double lot = CalculateLot(risk);
      if(lot > 0)
         trade.Buy(lot, _Symbol, ask, sl, tp, "Kourin Buy M15");
   }

   if(sellSignal)
   {
      double sl = recentHigh;
      double risk = sl - bid;
      if(risk <= 0) return;
      double tp = bid - risk * RR;
      double lot = CalculateLot(risk);
      if(lot > 0)
         trade.Sell(lot, _Symbol, bid, sl, tp, "Kourin Sell M15");
   }
}

//+------------------------------------------------------------------+
bool IsNewBar()
{
   static datetime lastBarTime = 0;
   datetime currentBarTime = iTime(_Symbol, PERIOD_M15, 0);
   if(currentBarTime != lastBarTime)
   {
      lastBarTime = currentBarTime;
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
bool IsTradingTime()
{
   MqlDateTime timeStruct;
   TimeToStruct(TimeCurrent(), timeStruct);
   int hour = timeStruct.hour;
   if(EndHour == 24)
      return hour >= StartHour;
   return hour >= StartHour && hour < EndHour;
}

//+------------------------------------------------------------------+
bool SpreadOK()
{
   int spread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   return spread <= MaxSpreadPoints;
}

//+------------------------------------------------------------------+
bool HasOpenPosition()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(!PositionSelectByTicket(ticket))
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         PositionGetInteger(POSITION_MAGIC) == (long)MagicNumber)
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
double GetRecentHigh(int bars)
{
   double high = iHigh(_Symbol, PERIOD_M15, 1);
   for(int i = 2; i <= bars; i++)
   {
      double h = iHigh(_Symbol, PERIOD_M15, i);
      if(h > high) high = h;
   }
   return high;
}

//+------------------------------------------------------------------+
double GetRecentLow(int bars)
{
   double low = iLow(_Symbol, PERIOD_M15, 1);
   for(int i = 2; i <= bars; i++)
   {
      double l = iLow(_Symbol, PERIOD_M15, i);
      if(l < low) low = l;
   }
   return low;
}

//+------------------------------------------------------------------+
double CalculateLot(double riskPrice)
{
   double balance   = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = balance * RiskPercent / 100.0;
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0 || tickValue <= 0)
      return SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);

   double riskPerLot = riskPrice / tickSize * tickValue;
   if(riskPerLot <= 0)
      return SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);

   double lot     = riskMoney / riskPerLot;
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   lot = MathFloor(lot / lotStep) * lotStep;
   if(lot < minLot) lot = minLot;
   if(lot > maxLot) lot = maxLot;
   return lot;
}

//+------------------------------------------------------------------+
