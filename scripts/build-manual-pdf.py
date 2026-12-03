#!/usr/bin/env python3
"""Render the 62-chapter OS-anything Markdown manual as a print-ready PDF."""
from __future__ import annotations

import html
import re
import sys
from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfgen.canvas import Canvas
from reportlab.platypus import (
    PageBreak,
    Paragraph,
    Preformatted,
    SimpleDocTemplate,
    Spacer,
)

ROOT = Path(__file__).resolve().parents[1]
PARTS = [
    ROOT / "docs/manual/part-1-getting-started.md",
    ROOT / "docs/manual/part-2-desktop-and-applications.md",
    ROOT / "docs/manual/part-3-system-maintenance.md",
    ROOT / "docs/manual/part-4-security-recovery-reference.md",
]
DEFAULT_OUTPUT = ROOT / "dist/OS-anything-User-Manual.pdf"


def inline_markup(value: str) -> str:
    value = html.escape(value, quote=False)
    value = re.sub(r"`([^`]+)`", r'<font name="Courier" size="8">\1</font>', value)
    value = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", value)
    value = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"<i>\1</i>", value)
    value = re.sub(
        r"\[([^\]]+)\]\((https?://[^ )]+)\)",
        r'<link href="\2" color="#9f1d2d"><u>\1</u></link>',
        value,
    )
    return value


def build(output: Path) -> int:
    missing = [str(path) for path in PARTS if not path.is_file()]
    if missing:
        raise SystemExit("Missing manual source files: " + ", ".join(missing))

    styles = getSampleStyleSheet()
    styles.add(ParagraphStyle(
        name="CoverTitle", parent=styles["Title"], fontName="Helvetica-Bold",
        fontSize=27, leading=33, alignment=TA_CENTER, textColor=colors.HexColor("#9f1d2d"),
        spaceAfter=12,
    ))
    styles.add(ParagraphStyle(
        name="CoverSub", parent=styles["Normal"], fontSize=13, leading=19,
        alignment=TA_CENTER, textColor=colors.HexColor("#333333"),
    ))
    styles.add(ParagraphStyle(
        name="PartHeading", parent=styles["Heading1"], fontSize=17, leading=22,
        textColor=colors.HexColor("#9f1d2d"), spaceAfter=10,
    ))
    styles.add(ParagraphStyle(
        name="ChapterHeading", parent=styles["Heading2"], fontSize=15, leading=19,
        textColor=colors.HexColor("#161616"), spaceAfter=10,
    ))
    styles.add(ParagraphStyle(
        name="BodyTextOS", parent=styles["BodyText"], fontSize=9.2, leading=13.2,
        spaceAfter=6, allowWidows=0, allowOrphans=0,
    ))
    styles.add(ParagraphStyle(
        name="BulletOS", parent=styles["BodyTextOS"], leftIndent=13, firstLineIndent=-8,
        spaceAfter=3,
    ))
    styles.add(ParagraphStyle(
        name="QuoteOS", parent=styles["BodyTextOS"], leftIndent=12, rightIndent=12,
        borderColor=colors.HexColor("#9f1d2d"), borderWidth=1, borderPadding=6,
        textColor=colors.HexColor("#444444"),
    ))
    styles.add(ParagraphStyle(
        name="SmallOS", parent=styles["BodyText"], fontSize=8, leading=11,
        textColor=colors.HexColor("#555555"), alignment=TA_CENTER,
    ))

    story = [
        Spacer(1, 45 * mm),
        Paragraph("OS-anything", styles["CoverTitle"]),
        Paragraph("User Manual", styles["CoverTitle"]),
        Spacer(1, 5 * mm),
        Paragraph("Development edition · Debian 12 Bookworm · i386", styles["CoverSub"]),
        Spacer(1, 8 * mm),
        Paragraph("62 chapters across four practical parts", styles["CoverSub"]),
        Spacer(1, 30 * mm),
        Paragraph(
            "<b>Important development notice</b><br/>"
            "This manual describes a work-in-progress operating-system project. "
            "The first ISO has been built and structurally inspected. Its extracted live "
            "kernel/initramfs also passed a QEMU TCG boot test to LightDM, but ISO bootloader "
            "startup, visible desktop rendering, installer operation, physical hardware "
            "compatibility and release readiness are not yet verified. Do not use a development "
            "system or install it on a disk containing important data.",
            styles["QuoteOS"],
        ),
        Spacer(1, 12 * mm),
        Paragraph("Project source and current test status: github.com/idealnoerazvitie-star/OS-anything", styles["SmallOS"]),
        PageBreak(),
    ]

    chapter_count = 0
    for part_index, path in enumerate(PARTS):
        lines = path.read_text(encoding="utf-8").splitlines()
        in_code = False
        code_lines: list[str] = []
        paragraph_lines: list[str] = []
        part_has_chapter = False

        def flush_paragraph() -> None:
            if paragraph_lines:
                text = " ".join(line.strip() for line in paragraph_lines)
                story.append(Paragraph(inline_markup(text), styles["BodyTextOS"]))
                paragraph_lines.clear()

        def flush_code() -> None:
            if code_lines:
                story.append(Preformatted(
                    "\n".join(code_lines),
                    ParagraphStyle(
                        name="CodeOS", fontName="Courier", fontSize=7.4, leading=9.2,
                        leftIndent=7, rightIndent=7, borderColor=colors.HexColor("#cccccc"),
                        borderWidth=0.5, borderPadding=5, backColor=colors.HexColor("#f5f5f5"),
                    ),
                ))
                story.append(Spacer(1, 4))
                code_lines.clear()

        for raw in lines:
            line = raw.rstrip()
            if line.startswith("```"):
                flush_paragraph()
                if in_code:
                    flush_code()
                    in_code = False
                else:
                    in_code = True
                continue
            if in_code:
                code_lines.append(line)
                continue
            if not line.strip():
                flush_paragraph()
                continue
            if line.startswith("# Part "):
                flush_paragraph()
                if part_index > 0:
                    story.append(PageBreak())
                story.append(Paragraph(inline_markup(line[2:]), styles["PartHeading"]))
                continue
            if re.match(r"^##\s+\d+\.", line):
                flush_paragraph()
                if part_has_chapter:
                    story.append(PageBreak())
                part_has_chapter = True
                chapter_count += 1
                story.append(Paragraph(inline_markup(line[3:]), styles["ChapterHeading"]))
                continue
            if line.startswith("### "):
                flush_paragraph()
                story.append(Paragraph(inline_markup(line[4:]), styles["Heading3"]))
                continue
            if line.startswith("**OS-anything User Manual"):
                flush_paragraph()
                story.append(Paragraph(inline_markup(line.replace("**", "")), styles["SmallOS"]))
                story.append(Spacer(1, 5))
                continue
            if line.startswith("**") and line.endswith("**") and len(line) > 4:
                flush_paragraph()
                story.append(Paragraph(inline_markup(line), styles["BodyTextOS"]))
                continue
            if line.startswith("> "):
                flush_paragraph()
                story.append(Paragraph(inline_markup(line[2:]), styles["QuoteOS"]))
                story.append(Spacer(1, 4))
                continue
            if line.startswith("- ") or re.match(r"^\d+\.\s", line):
                flush_paragraph()
                item = line[2:] if line.startswith("- ") else re.sub(r"^\d+\.\s", "", line)
                story.append(Paragraph("• " + inline_markup(item), styles["BulletOS"]))
                continue
            if line.strip() in ("---", "***"):
                flush_paragraph()
                story.append(Spacer(1, 4))
                continue
            paragraph_lines.append(line)

        flush_paragraph()
        if in_code:
            flush_code()

    if chapter_count != 62:
        raise SystemExit(f"Expected exactly 62 chapters, found {chapter_count}")

    output.parent.mkdir(parents=True, exist_ok=True)

    def footer(canvas: Canvas, doc) -> None:
        canvas.saveState()
        width, _ = A4
        canvas.setStrokeColor(colors.HexColor("#9f1d2d"))
        canvas.setLineWidth(0.6)
        canvas.line(18 * mm, 15 * mm, width - 18 * mm, 15 * mm)
        canvas.setFont("Helvetica", 8)
        canvas.setFillColor(colors.HexColor("#555555"))
        canvas.drawString(18 * mm, 10 * mm, "OS-anything · Development manual")
        canvas.drawRightString(width - 18 * mm, 10 * mm, f"Page {doc.page}")
        canvas.restoreState()

    document = SimpleDocTemplate(
        str(output), pagesize=A4, rightMargin=18 * mm, leftMargin=18 * mm,
        topMargin=17 * mm, bottomMargin=22 * mm,
        title="OS-anything User Manual",
        author="OS-anything Project",
        subject="62-chapter user manual for the Debian-based i386 OS project",
    )
    document.build(story, onFirstPage=footer, onLaterPages=footer)
    print(f"Created {output}")
    print(f"Source chapters: {chapter_count}")
    return chapter_count


if __name__ == "__main__":
    destination = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else DEFAULT_OUTPUT
    build(destination)
