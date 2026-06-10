# FX自動売買ツール

- **作業の記録**: [WORKLOG.md](./WORKLOG.md)

## 現状

- **MT5 EA v01** あり（ChatGPT 設計ベース）: `src/mt5/Kourin_FX_DayTrade_M15_v01.mq5`
- 要約: [docs/chatgpt-fx-system-summary.md](./docs/chatgpt-fx-system-summary.md)
- ブローカー調査: [docs/broker-research-2026.md](./docs/broker-research-2026.md)
- 夫婦4口座ロードマップ: [docs/couple-4account-roadmap.md](./docs/couple-4account-roadmap.md) / **PDF** [docs/couple-4account-roadmap.pdf](./docs/couple-4account-roadmap.pdf)（再生成: `python3 scripts/generate_roadmap_pdf.py`）
- 自己アフィ: [docs/self-affiliate-gaitame-oanda.md](./docs/self-affiliate-gaitame-oanda.md)

## 次にやること

1. [docs/mt5-setup.md](./docs/mt5-setup.md) の手順でコンパイル・バックテスト
2. [WORKLOG.md](./WORKLOG.md) にブローカー名を追記
3. テスター結果を見て v02 フィルター検討
