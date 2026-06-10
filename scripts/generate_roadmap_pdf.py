#!/usr/bin/env python3
"""Generate couple-4account-roadmap.pdf with embedded Japanese font."""
from pathlib import Path

from fpdf import FPDF

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "couple-4account-roadmap.pdf"
FONT = Path("/System/Library/Fonts/Supplemental/Arial Unicode.ttf")


class RoadmapPDF(FPDF):
    def footer(self):
        self.set_y(-12)
        self.set_font("JP", size=8)
        self.set_text_color(100, 100, 100)
        self.cell(0, 8, f"- {self.page_no()} -", align="C")


def reset_x(pdf: RoadmapPDF):
    pdf.set_x(pdf.l_margin)


def add_heading(pdf: RoadmapPDF, text: str, level: int = 2):
    reset_x(pdf)
    pdf.ln(4 if level == 2 else 2)
    pdf.set_font("JP", size=14 if level == 1 else 11)
    pdf.set_text_color(17, 24, 39)
    pdf.multi_cell(0, 7, text)
    if level == 1:
        pdf.set_draw_color(230, 0, 18)
        pdf.set_line_width(0.6)
        pdf.line(10, pdf.get_y(), 200, pdf.get_y())
    pdf.ln(2)


def add_body(pdf: RoadmapPDF, text: str, size: int = 9):
    reset_x(pdf)
    pdf.set_font("JP", size=size)
    pdf.set_text_color(30, 30, 30)
    pdf.multi_cell(0, 5, text)


def add_bullet(pdf: RoadmapPDF, items: list[str]):
    reset_x(pdf)
    pdf.set_font("JP", size=9)
    pdf.set_text_color(30, 30, 30)
    for item in items:
        reset_x(pdf)
        pdf.multi_cell(0, 5, f"- {item}")
    pdf.ln(1)


def add_table(pdf: RoadmapPDF, headers: list[str], rows: list[list[str]], col_widths: list[int]):
    reset_x(pdf)
    pdf.set_font("JP", size=8)
    pdf.set_fill_color(243, 244, 246)
    pdf.set_text_color(30, 30, 30)
    for i, h in enumerate(headers):
        pdf.cell(col_widths[i], 7, h, border=1, fill=True)
    pdf.ln()
    for row in rows:
        pdf.set_x(pdf.l_margin)
        for i, cell in enumerate(row):
            pdf.cell(col_widths[i], 7, cell, border=1)
        pdf.ln()
    pdf.ln(2)


def main():
    if not FONT.exists():
        raise SystemExit(f"Font not found: {FONT}")

    pdf = RoadmapPDF(orientation="P", unit="mm", format="A4")
    pdf.set_auto_page_break(auto=True, margin=15)
    pdf.add_page()
    pdf.add_font("JP", "", str(FONT))
    pdf.set_font("JP", size=10)

    add_heading(pdf, "夫婦4口座・最強契約ロードマップ", 1)
    add_body(
        pdf,
        "外為ファイネスト × OANDA ／ MT5 EA（Kourin_FX_DayTrade_M15_v01）\n"
        "更新: 2026-05-31（モッピー実条件反映）",
        8,
    )

    add_heading(pdf, "1. 4口座の役割（確定版）")
    add_table(
        pdf,
        ["#", "名義", "ブローカー", "役割", "自己アフィ"],
        [
            ["1", "夫", "外為ファイネスト MT5", "EA本番第一", "A8"],
            ["2", "妻", "外為ファイネスト MT5", "EA第二 or デモ", "A8別"],
            ["3", "夫", "OANDA スタンダード MT5", "検証・20万ドル", "モッピーのみ"],
            ["4", "妻", "OANDA スタンダード MT5", "約定比較", "公式CBのみ"],
        ],
        [10, 12, 48, 48, 42],
    )
    add_body(pdf, "裁量MT5はEA不可。外為どっとコムは本プランに含めない。", 8)

    add_heading(pdf, "2. モッピー実条件（OANDA・夫のみ）")
    reset_x(pdf)
    pdf.set_fill_color(254, 242, 242)
    pdf.set_font("JP", size=9)
    pdf.multi_cell(
        0,
        5,
        "【獲得条件】新規口座開設後60日以内、新規注文累計20万ドル以上（OANDA初利用者）\n"
        "【世帯】同一世帯・同一人物の複数申込は対象外 → モッピーは夫1件のみ\n"
        "【IP】同一IPの2回目以降の申込は対象外",
        border=1,
        fill=True,
    )
    pdf.ln(3)
    add_body(
        pdf,
        "その他NG: 広告ページ以外、CFDのみ、デモ、除外ペア、即全額出金、OANDAへポイント問合せ",
    )
    add_bullet(
        pdf,
        [
            "口座開設: モッピー広告→口座開設→メール→フォーム→本人確認",
            "本人確認URLはコピー→Safari/Chromeに貼付（Gmailアプリ内で開かない）",
            "60日以内に20万ドル達成。広告主メールは承認まで保管",
            "問合せ: モッピーのみ（否認75日以内／判定中75日以内）",
        ],
    )
    reset_x(pdf)
    pdf.set_fill_color(240, 253, 244)
    pdf.multi_cell(
        0,
        5,
        "妻のOANDA: モッピー経由しない。夫開設の1週間後に公式のみ。",
        border=1,
        fill=True,
    )

    add_heading(pdf, "3. 20万ドル達成試算（夫・USDJPY）")
    add_body(pdf, "1新規注文≒1,000通貨(0.01ロット)≒約1,000ドルと仮定。OANDA履歴で要確認。")
    add_table(
        pdf,
        ["ロット", "1注文", "回数目安", "備考"],
        [
            ["0.01", "約1,000 USD", "約200回", "回数多・コスト増"],
            ["0.1", "約10,000 USD", "約20回", "証拠金5〜15万円目安"],
            ["1.0", "約100,000 USD", "約2回", "スリッページ注意"],
        ],
        [22, 38, 38, 72],
    )
    add_body(pdf, "推奨: 0.01で1回約定→カウント確認→0.05〜0.1ロットで分割達成")

    pdf.add_page()
    add_heading(pdf, "4. 収支シミュレーション（4口座合計）")
    add_table(
        pdf,
        ["項目", "金額"],
        [
            ["モッピー（夫OANDA）", "+約80,000円"],
            ["A8×2（ファイネスト）", "+約40,000円"],
            ["公式キャンペーン", "+約4,000円"],
            ["取引コスト", "▲3,000〜50,000円"],
            ["手取り目安", "約7万〜12万円（中央値約9万）"],
        ],
        [90, 90],
    )
    add_body(pdf, "モッピー単体: 80,000円−達成コスト→約3万〜7.7万円")

    add_heading(pdf, "5. 8週間ロードマップ")
    add_body(
        pdf,
        "Week0 準備 … モッピー条件/20万ドル試算/A8登録\n"
        "Week1 開設 … 夫Finest→妻Finest→夫OANDA(モッピー)→妻OANDA(公式・1週後)\n"
        "Week2 成果 … ファイネスト1取引×2/夫OANDA積み上げ\n"
        "Week3 EA … 全口座デモ\n"
        "Week4 本番 … 夫Finest RiskPercent=0.5\n"
        "Week6 拡大 … 妻Finest/OANDA比較\n"
        "Week8+ 回収 … モッピー・A8・公式CB",
    )
    add_heading(pdf, "Phase 1 開設順（1日1口座）")
    add_table(
        pdf,
        ["順", "名義", "ブローカー", "経路"],
        [
            ["1", "夫", "外為ファイネスト", "A8+公式CB"],
            ["2", "妻", "外為ファイネスト", "妻A8+公式CB"],
            ["3", "夫", "OANDA", "モッピー"],
            ["4", "妻", "OANDA", "公式直"],
        ],
        [12, 18, 55, 95],
    )

    add_heading(pdf, "6. 否認NG（必読）")
    add_bullet(
        pdf,
        [
            "妻がモッピー経由でOANDA申込",
            "夫のリンクを妻の端末で開く",
            "同一IPで夫婦続けてOANDA申込",
            "OANDAにポイント問い合わせ",
            "本人確認URLをメールアプリ内で開く",
            "除外ペア・CFDのみ・デモのみ・開設直後全額出金",
        ],
    )

    add_heading(pdf, "7. チェックリスト")
    add_body(pdf, "夫OANDA: モッピー経由/URL貼付/スタンダードMT5/60日20万ドル/問合せモッピーのみ")
    add_body(pdf, "妻OANDA: モッピー未使用/夫の1週間後/公式のみ")
    add_body(pdf, "ファイネスト: 各A8・公式CB・MT5・1回取引")

    add_heading(pdf, "8. 今日やること")
    add_bullet(
        pdf,
        [
            "夫: 0.01ロット1回でドル換算を確認し20万ドル達成表を確定",
            "夫: モッピー広告ページから口座開設",
            "妻: 夫OANDAの1週間後に公式のみで4口目開設",
        ],
    )

    pdf.output(str(OUT))
    print(f"Wrote {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
