# FX自動売買 — 作業ログ

最終更新: 2026-05-31（外為ファイネスト採用決定・EA本番先）

---

## 現状

| 項目 | 内容 |
|------|------|
| 方針 | 検証用土台優先（資金防衛・1%リスク） |
| プラットフォーム | **MT5** / MQL5 |
| 銘柄 | **USDJPY** M15 デイトレ |
| EA | `Kourin_FX_DayTrade_M15_v01` → `src/mt5/` |
| 元資料 | PDF → `docs/chatgpt-fx-system-summary.md` |

---

## ファイル一覧

| ファイル | 用途 |
|----------|------|
| `docs/chatgpt-fx-system-summary.md` | ChatGPT 会話の要約 |
| `docs/mt5-setup.md` | MT5 への入れ方・テスター設定 |
| `src/mt5/Kourin_FX_DayTrade_M15_v01.mq5` | EA 本体（PDFコードを整形・コンパイル向け） |

---

## ブローカー調査（2026-05-31）

詳細: [docs/broker-research-2026.md](./docs/broker-research-2026.md)  
自己アフィ: [docs/self-affiliate-gaitame-oanda.md](./docs/self-affiliate-gaitame-oanda.md)

| 優先 | 国内業者 | 用途 |
|------|----------|------|
| 1 | **外為ファイネスト** | MT5・EA制限なし（公式）→ **第一候補**（※外為どっとコムは別社） |
| 2 | **OANDA Japan**（東京サーバー・スタンダード・MT5） | 0.01ロット・データ・比較検証 |
| 3 | フィリップ証券 / FXTF | スプレッド・コスト比較（任意） |
| 後回し | 海外FX | 税制・保護の面で初期フェーズ非推奨 |

## 次の一手

- [ ] [夫婦4口座ロードマップ](./docs/couple-4account-roadmap.md) Phase0〜1（世帯ルール確認→開設4日）
- [ ] **外為ファイネスト**×2 + **OANDA**×2 でデモ → MT5 に EA 配置
- [ ] RiskPercent 0.5 で DD・連敗を確認
- [ ] デモ運用 3〜6ヶ月 → v02 フィルター

**採用ブローカー（決定 2026-05-31）**

- **EA本番:** 外為ファイネスト（gaitamefinest.com）— 契約進行中
- **比較・検証:** OANDA スタンダード MT5（後続）
- **見送り:** 外為どっとコム（A8 7,140円／EA非対応のため）

| 名義 | ブローカー | 役割 |
|------|------------|------|
| 夫 | 外為ファイネスト MT5 | EA本番第一 |
| 妻 | 外為ファイネスト MT5 | EA本番第二 or デモ |
| 夫 | OANDA スタンダード MT5 | 検証・データ |
| 妻 | OANDA スタンダード MT5 | 比較監視 |

詳細: [docs/couple-4account-roadmap.md](./docs/couple-4account-roadmap.md)

---

## セッションメモ

### 2026-05-31

- ChatGPT 共有は URL から読めず → **PDF で共有**（`自動売買システム - FX自動売買システム.pdf`）
- 要約と EA を `fx-trading/` に配置
- レバ方針: 実効2〜5倍、1回損失0.5〜1%

### 2026-05-31（着手）

- 光輪サイト作業のあと FX に切り替え
- 当初リポジトリは README のみ

### 2026-05-31（ブローカー）

- A8に外為ファイネストなし → 外為どっとコム（7,140円）はEA優先で見送り
- **外為ファイネスト**を契約（MT5・EA本番）
