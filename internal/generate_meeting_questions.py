#!/usr/bin/env python3
"""Generate First Client Meeting discovery questions cheat sheet PDF."""

from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib.colors import HexColor, white
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_LEFT
import os

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT = os.path.join(REPO_ROOT, "internal", "meeting-questions.pdf")
LOGO = os.path.join(REPO_ROOT, "design", "logo-one-line-white.png")

PURPLE    = HexColor("#652c91")
DARK      = HexColor("#4d4352")
LIGHT     = HexColor("#b2a7b8")
GREEN     = HexColor("#00927e")
DEEP_GREEN = HexColor("#005c4e")
BG_ROW    = HexColor("#f7f4f9")
BG_SECTION = HexColor("#f0eaf6")

W, H = A4
MARGIN_X = 18 * mm

SECTIONS = [
    {
        "title": "Situation & Fit",
        "items": [
            ("How big is the company?", None),
            ("How many active projects are you running?", None),
            ("What made you reach out now — what’s the trigger?",
             "You know: capacity issues + silos between security, infra & dev teams."),
            ("What’s the most painful thing your team is dealing with today?",
             "Pre-fill: capacity constraints, team silos."),
            ("Have you worked with external consultants before? How did that go?", None),
            ("What does success look like in 3–6 months?", None),
        ],
    },
    {
        "title": "Security",
        "items": [
            ("Have you ever had a security incident or breach?", None),
            ("When was your last security audit, if ever?", None),
            ("Who owns security today — dedicated team, shared, or nobody?", None),
            ("Do you have any compliance requirements? (GDPR, SOC 2, ISO 27001…)", None),
            ("Are you using or planning to use AI agents?",
             "If yes → send the “Hire Your First AI Agent Securely” checklist after the call."),
        ],
    },
    {
        "title": "Infrastructure",
        "items": [
            ("What cloud providers are you on? Any multi-cloud?", None),
            ("Do you have Infrastructure as Code today?", None),
            ("Do you have a Disaster Recovery plan — and has it been tested?", None),
            ("What’s your observability setup? Metrics, logs, tracing?", None),
            ("How bad is alert fatigue on your team?",
             "Optional — skip if they look confused by the term."),
        ],
    },
    {
        "title": "Cost",
        "items": [
            ("What’s your rough monthly cloud spend?", None),
            ("Any areas where you suspect you’re overspending?", None),
        ],
    },
    {
        "title": "Automation & Ops",
        "items": [
            ("What repetitive work eats your team’s time that you wish was gone?", None),
            ("Do you have runbooks or playbooks for incidents?", None),
            ("How does on-call work for you today?", None),
        ],
    },
    {
        "title": "Engagement",
        "items": [
            ("Who are the decision makers on your side?", None),
            ("One-time, project, or ongoing support?", None),
            ("Timeline / urgency?", None),
            ("Budget range?", None),
        ],
    },
]


def draw_header(c):
    header_h = 22 * mm
    c.setFillColor(PURPLE)
    c.rect(0, H - header_h, W, header_h, fill=1, stroke=0)
    logo_h = 11 * mm
    logo_w = logo_h * 3.8
    logo_y = H - header_h + (header_h - logo_h) / 2
    c.drawImage(LOGO, MARGIN_X, logo_y, width=logo_w, height=logo_h,
                preserveAspectRatio=True, mask="auto")
    c.setFont("Helvetica", 8)
    c.setFillColor(white)
    c.drawRightString(W - MARGIN_X, logo_y + 3 * mm, "timelessrelic.com")
    return header_h


def draw_footer(c):
    footer_h = 14 * mm
    c.setFillColor(DARK)
    c.rect(0, 0, W, footer_h, fill=1, stroke=0)
    c.setFont("Helvetica", 8)
    c.setFillColor(LIGHT)
    c.drawCentredString(W / 2, footer_h / 2 - 2 * mm, "Timeless Relic LLC")


def draw_pdf():
    c = canvas.Canvas(OUTPUT, pagesize=A4)
    c.setTitle("First Client Meeting — Discovery Questions")
    c.setAuthor("Timeless Relic")

    # ── Page 1 header ────────────────────────────────────────────────────────
    header_h = draw_header(c)

    # ── Title block ─────────────────────────────────────────────────────────
    title_top = H - header_h - 9 * mm

    c.setFont("Helvetica", 8.5)
    c.setFillColor(LIGHT)
    c.drawString(MARGIN_X, title_top, "FIRST CLIENT MEETING")

    c.setFont("Helvetica-Bold", 20)
    c.setFillColor(PURPLE)
    c.drawString(MARGIN_X, title_top - 8 * mm, "Discovery Questions")

    rule_y = title_top - 13 * mm
    c.setStrokeColor(GREEN)
    c.setLineWidth(2)
    c.line(MARGIN_X, rule_y, W - MARGIN_X, rule_y)

    # ── Styles ───────────────────────────────────────────────────────────────
    item_style = ParagraphStyle(
        "item", fontName="Helvetica", fontSize=9, leading=12,
        textColor=DARK, alignment=TA_LEFT,
    )
    note_style = ParagraphStyle(
        "note", fontName="Helvetica-Oblique", fontSize=7.5, leading=10,
        textColor=LIGHT, alignment=TA_LEFT, spaceBefore=1,
    )
    section_style = ParagraphStyle(
        "section", fontName="Helvetica-Bold", fontSize=8, leading=10,
        textColor=PURPLE, alignment=TA_LEFT,
    )

    text_x = MARGIN_X
    text_w = W - 2 * MARGIN_X
    item_pad_v = 1.6 * mm
    section_gap_before = 2.5 * mm
    section_gap_after = 1 * mm

    y = rule_y - 4 * mm
    row_index = 0

    for section in SECTIONS:
        # Page break before Engagement
        if section["title"] == "Engagement":
            draw_footer(c)
            c.showPage()
            draw_header(c)
            y = H - header_h - 10 * mm
            row_index = 0  # reset zebra stripe

        # Section header row
        section_label = section["title"].upper()
        p_sec = Paragraph(section_label, section_style)
        _, sec_h = p_sec.wrap(W - 2 * MARGIN_X, 30)
        sec_row_h = sec_h + 3.5 * mm

        y -= section_gap_before

        c.setFillColor(BG_SECTION)
        c.rect(MARGIN_X - 3 * mm, y - sec_row_h,
               W - 2 * (MARGIN_X - 3 * mm), sec_row_h + 1 * mm,
               fill=1, stroke=0)

        c.setFillColor(PURPLE)
        c.rect(MARGIN_X - 3 * mm, y - sec_row_h,
               1.5 * mm, sec_row_h + 1 * mm,
               fill=1, stroke=0)

        p_sec.drawOn(c, MARGIN_X + 1 * mm, y - sec_row_h + 2 * mm)
        y -= sec_row_h + section_gap_after

        # Items
        for title, note in section["items"]:
            p_title = Paragraph(title, item_style)
            _, th = p_title.wrap(text_w, 200)
            p_note = None
            nh = 0
            if note:
                p_note = Paragraph(note, note_style)
                _, nh = p_note.wrap(text_w, 200)

            row_h = th + (nh + 1 * mm if note else 0) + item_pad_v * 2

            if row_index % 2 == 0:
                c.setFillColor(BG_ROW)
                c.rect(MARGIN_X - 3 * mm, y - row_h,
                       W - 2 * (MARGIN_X - 3 * mm), row_h,
                       fill=1, stroke=0)

            text_y = y - item_pad_v - th + 1 * mm
            p_title.drawOn(c, text_x, text_y)
            if p_note:
                p_note.drawOn(c, text_x, text_y - nh - 0.5 * mm)

            y -= row_h
            row_index += 1

    draw_footer(c)
    c.save()
    print(f"PDF saved to: {OUTPUT}")


if __name__ == "__main__":
    draw_pdf()
