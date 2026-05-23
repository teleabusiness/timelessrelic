#!/usr/bin/env python3
"""Generate the 'Hire Your First AI Agent Securely' lead magnet checklist PDF."""

from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib.colors import HexColor, white, black
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_LEFT
import os

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT = os.path.join(REPO_ROOT, "timelessrelic.com", "public", "freebies", "checklist-hire-ai-agent-securely.pdf")
LOGO = os.path.join(REPO_ROOT, "design", "logo-one-line-white.png")

# Brand colors
PURPLE = HexColor("#652c91")
DARK = HexColor("#4d4352")
LIGHT = HexColor("#b2a7b8")
GREEN = HexColor("#00927e")
DEEP_GREEN = HexColor("#005c4e")
BG = white

W, H = A4  # 595.28 x 841.89 pt

MARGIN_X = 18 * mm
MARGIN_TOP = 14 * mm
MARGIN_BOTTOM = 18 * mm

CHECKLIST_ITEMS = [
    (
        "Have all your infrastructure as code",
        "AI LLMs shine at handling text.",
    ),
    (
        "No secrets or API keys in the repository",
        None,
    ),
    (
        "Easy and fast way to rotate all your secrets",
        "In case of leak.",
    ),
    (
        "Backup of your data",
        "Ideally more than once a day.",
    ),
    (
        "A well defined and tested Disaster Recovery Plan",
        None,
    ),
    (
        "Access / audit logs",
        None,
    ),
    (
        "Least privilege for the agent",
        "It should only have access to what it strictly needs — read-only where possible, scoped API keys, no cross-system admin rights.",
    ),
    (
        "Limit what data the agent can see",
        "Don't connect it to your whole database if it only needs one table.",
    ),
    (
        "Human in the loop for high-stakes or irreversible actions",
        "Require human approval before execution — e.g. protect your main branch so the agent can only open pull requests, never push directly.",
    ),
    (
        "Separate credentials for AI agents",
        None,
    ),
]

CLOSING = "<b>In Short:</b> Start by treating your AI agent as you would treat a junior engineer. Supervise it and scale from there."


def draw_pdf():
    c = canvas.Canvas(OUTPUT, pagesize=A4)
    c.setTitle("Checklist: Hire Your First AI Agent Securely")
    c.setAuthor("Timeless Relic")
    c.setSubject("AI Security Checklist")

    # ── Header bar ──────────────────────────────────────────────────────────
    header_h = 22 * mm
    c.setFillColor(PURPLE)
    c.rect(0, H - header_h, W, header_h, fill=1, stroke=0)

    # Logo (left-aligned in header)
    logo_h = 11 * mm
    logo_w = logo_h * 3.8  # approximate aspect ratio
    logo_y = H - header_h + (header_h - logo_h) / 2
    c.drawImage(LOGO, MARGIN_X, logo_y, width=logo_w, height=logo_h, preserveAspectRatio=True, mask="auto")

    # Site URL (right side of header)
    c.setFont("Helvetica", 8)
    c.setFillColor(white)
    url_text = "timelessrelic.com"
    c.drawRightString(W - MARGIN_X, logo_y + 3 * mm, url_text)

    # ── Title block ─────────────────────────────────────────────────────────
    title_top = H - header_h - 10 * mm

    c.setFont("Helvetica", 9)
    c.setFillColor(LIGHT)
    c.drawString(MARGIN_X, title_top, "CHECKLIST")

    c.setFont("Helvetica-Bold", 22)
    c.setFillColor(PURPLE)
    # Wrap title across two lines if needed
    line1 = "Hire Your First AI Agent"
    line2 = "Securely"
    c.drawString(MARGIN_X, title_top - 9 * mm, line1)
    c.drawString(MARGIN_X, title_top - 17 * mm, line2)

    # Green accent rule under title
    rule_y = title_top - 20 * mm
    c.setStrokeColor(GREEN)
    c.setLineWidth(2)
    c.line(MARGIN_X, rule_y, W - MARGIN_X, rule_y)

    # ── Checklist items ─────────────────────────────────────────────────────
    item_top = rule_y - 7 * mm
    box_size = 4.5 * mm
    item_gap = 9.2 * mm   # vertical spacing between items
    text_x = MARGIN_X + box_size + 4 * mm
    text_w = W - text_x - MARGIN_X

    body_style = ParagraphStyle(
        "body",
        fontName="Helvetica",
        fontSize=9.5,
        leading=13,
        textColor=DARK,
        alignment=TA_LEFT,
    )
    note_style = ParagraphStyle(
        "note",
        fontName="Helvetica-Oblique",
        fontSize=8.5,
        leading=11,
        textColor=LIGHT,
        alignment=TA_LEFT,
        spaceBefore=1,
    )

    y = item_top
    for i, (title, note) in enumerate(CHECKLIST_ITEMS):
        # Measure text height
        p_title = Paragraph(title, body_style)
        p_title_w, p_title_h = p_title.wrap(text_w, 200)
        p_note = None
        p_note_h = 0
        if note:
            p_note = Paragraph(note, note_style)
            _, p_note_h = p_note.wrap(text_w, 200)

        row_h = max(box_size, p_title_h + (p_note_h + 1 * mm if p_note else 0))

        # Alternate row background
        if i % 2 == 0:
            c.setFillColor(HexColor("#f7f4f9"))
            c.rect(MARGIN_X - 3 * mm, y - row_h - 2 * mm,
                   W - 2 * (MARGIN_X - 3 * mm), row_h + 4 * mm,
                   fill=1, stroke=0)

        # Checkbox (acroform)
        box_y = y - box_size + 1 * mm
        field_name = f"item_{i+1}"
        c.acroForm.checkbox(
            name=field_name,
            x=MARGIN_X,
            y=box_y,
            size=box_size,
            checked=False,
            fillColor=white,
            borderColor=PURPLE,
            borderWidth=1.2,
            textColor=PURPLE,
            forceBorder=True,
        )

        # Text
        text_y = y - p_title_h + 1 * mm
        p_title.drawOn(c, text_x, text_y)
        if p_note:
            p_note.drawOn(c, text_x, text_y - p_note_h - 0.5 * mm)

        y -= row_h + item_gap

    # ── Closing line ────────────────────────────────────────────────────────
    closing_style = ParagraphStyle(
        "closing",
        fontName="Helvetica-Oblique",
        fontSize=9.5,
        leading=13,
        textColor=white,
        alignment=1,  # centre
    )
    p_close = Paragraph(CLOSING, closing_style)
    box_w = W - 2 * (MARGIN_X - 3 * mm)
    p_close_w, p_close_h = p_close.wrap(box_w - 8 * mm, 100)
    box_h = p_close_h + 10 * mm
    closing_y = y - 3 * mm
    box_x = MARGIN_X - 3 * mm
    box_bottom = closing_y - box_h
    c.setFillColor(DEEP_GREEN)
    c.rect(box_x, box_bottom, box_w, box_h, fill=1, stroke=0)
    # Vertically centre text inside box
    text_y = box_bottom + (box_h - p_close_h) / 2
    p_close.drawOn(c, box_x + 4 * mm, text_y)

    # ── Need help? block ────────────────────────────────────────────────────
    need_help_y = box_bottom - 3 * mm  # below closing block
    c.setFont("Helvetica-Bold", 18)
    c.setFillColor(DARK)
    c.drawCentredString(W / 2, need_help_y - 7 * mm, "Need help?")

    nh_style = ParagraphStyle(
        "need_help",
        fontName="Helvetica",
        fontSize=10.5,
        leading=15,
        textColor=DARK,
        alignment=1,  # centre
    )
    nh_line1 = (
        'Book a call at <link href="https://cal.com/carneiro">'
        '<font color="#00927e"><b>cal.com/carneiro</b></font></link>'
    )
    nh_line2 = (
        'or send me an email to '
        '<link href="mailto:mail@miguelcarneiro.pt">'
        '<font color="#00927e"><b>mail@miguelcarneiro.pt</b></font></link>'
    )
    p_nh1 = Paragraph(nh_line1, nh_style)
    p_nh2 = Paragraph(nh_line2, nh_style)
    text_block_w = W - 2 * MARGIN_X
    p_nh1.wrap(text_block_w, 30)
    p_nh2.wrap(text_block_w, 30)
    p_nh1.drawOn(c, MARGIN_X, need_help_y - 16 * mm)
    p_nh2.drawOn(c, MARGIN_X, need_help_y - 23 * mm)

    # ── Footer ───────────────────────────────────────────────────────────────
    footer_h = 14 * mm
    footer_y = 0
    c.setFillColor(DARK)
    c.rect(0, footer_y, W, footer_h, fill=1, stroke=0)

    fy = footer_y + footer_h / 2 - 2 * mm

    c.setFont("Helvetica", 8)
    c.setFillColor(LIGHT)
    c.drawCentredString(W / 2, fy + 2.5 * mm, "Timeless Relic LLC")

    c.save()
    print(f"PDF saved to: {OUTPUT}")


if __name__ == "__main__":
    draw_pdf()
