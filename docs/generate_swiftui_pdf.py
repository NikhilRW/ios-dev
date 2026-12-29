"""Render the companion Markdown as a measured, paginated beginner workbook.

Install dependency: python -m pip install reportlab
Run from any directory: python docs/generate_swiftui_pdf.py
Only reportlab is required. No network access is used while generating the PDF.
"""

from __future__ import annotations

import argparse
import re
from pathlib import Path
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph


HERE = Path(__file__).resolve().parent
DEFAULT_SOURCE = HERE / "SwiftUI-Chapters-4-6.md"
DEFAULT_OUTPUT = HERE / "SwiftUI-Chapters-4-6.pdf"
WIDTH, HEIGHT = 612, 792  # US Letter
LEFT, RIGHT = 48, 48
TOP, BOTTOM = 730, 54
TEXT_WIDTH = WIDTH - LEFT - RIGHT
INK = colors.HexColor("#20283B")
PURPLE = colors.HexColor("#6941A5")
MUTED = colors.HexColor("#586174")
PALE = colors.HexColor("#F3F0F8")
CODE_SIZE, CODE_LEADING = 8.3, 11


def inline(text: str) -> str:
    """Escape source first, then support the workbook's small Markdown subset."""
    text = escape(text)
    text = re.sub(r"`([^`]+)`", r'<font name="Courier">\1</font>', text)
    text = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", text)
    return text


def blocks(page: str):
    lines = page.strip().splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        if line.startswith("```"):
            code = []
            i += 1
            while i < len(lines) and not lines[i].startswith("```"):
                code.append(lines[i])
                i += 1
            if i == len(lines):
                raise ValueError("Unclosed code fence")
            yield "code", code
            i += 1
            continue
        match = re.match(r"^(#{1,3}) (.+)$", line)
        if match:
            yield f"h{len(match[1])}", match[2]
            i += 1
            continue
        if line.startswith("- "):
            yield "bullet", line[2:]
            i += 1
            continue
        paragraph = [line]
        i += 1
        while (
            i < len(lines)
            and lines[i].strip()
            and not re.match(r"^(#{1,3} |```|- )", lines[i])
        ):
            paragraph.append(lines[i])
            i += 1
        yield "body", " ".join(paragraph)


def styles():
    base = dict(fontName="Helvetica", textColor=INK, alignment=TA_LEFT)
    return {
        "h1": ParagraphStyle("h1", fontSize=24, leading=28, **base),
        "h2": ParagraphStyle("h2", fontSize=17, leading=21, **base),
        "h3": ParagraphStyle("h3", fontSize=12, leading=16, **base),
        "body": ParagraphStyle("body", fontSize=10.3, leading=14.5, **base),
        "bullet": ParagraphStyle(
            "bullet", fontSize=10.3, leading=14.5, leftIndent=11, **base
        ),
    }


def wrapped_code(lines: list[str], width: float) -> list[str]:
    """Wrap long code visually; the original copyable source stays in Markdown.

    Continuation lines start with '> ' in the PDF only. Width is checked again
    before drawing, so accidental future overflow fails generation.
    """
    result = []
    char_width = pdfmetrics.stringWidth("M", "Courier", CODE_SIZE)
    max_chars = int(width // char_width)
    for line in lines:
        if "\t" in line:
            raise ValueError("Use spaces, not tabs, in code")
        continuation = False
        while len(line) > max_chars:
            cut = line.rfind(" ", 0, max_chars + 1)
            if cut < max_chars // 2:
                cut = max_chars
            chunk, line = line[:cut], line[cut:].lstrip()
            result.append(("> " if continuation else "") + chunk)
            continuation = True
            # Reserve the visual continuation prefix on subsequent lines.
            max_chars = int(width // char_width) - 2
        result.append(("> " if continuation else "") + line)
        max_chars = int(width // char_width)
    return result


def render(source: Path, output: Path) -> dict[str, int]:
    text = source.read_text(encoding="utf-8")
    pages = text.split("<!-- pagebreak -->")
    output.parent.mkdir(parents=True, exist_ok=True)
    # invariant=1 fixes PDF timestamps and IDs for repeatable output.
    pdf = canvas.Canvas(str(output), pagesize=(WIDTH, HEIGHT), invariant=1)
    pdf.setTitle("SwiftUI Chapters 4–6 | Nikhil's Beginner Workbook")
    pdf.setAuthor("SwiftUI Learning Companion")
    pdf.setSubject("Reusable views, bindings, lists, forms, navigation, and sheets")
    theme = styles()
    measured_blocks = 0
    code_lines = 0
    wrapped_lines = 0
    for number, page in enumerate(pages, 1):
        y = TOP
        pdf.setFillColor(PURPLE)
        pdf.setFont("Helvetica-Bold", 8)
        pdf.drawString(LEFT, 760, "SWIFTUI LAB  /  CHAPTERS 4–6")
        pdf.setStrokeColor(colors.HexColor("#DED6EB"))
        pdf.line(LEFT, 750, WIDTH - RIGHT, 750)
        for kind, value in blocks(page):
            if kind == "code":
                rows = wrapped_code(value, TEXT_WIDTH - 24)
                wrapped_lines += len(rows) - len(value)
                code_lines += len(value)
                height = len(rows) * CODE_LEADING + 18
                if y - height < BOTTOM:
                    raise ValueError(
                        f"Page {number}: code block exceeds content area by "
                        f"{BOTTOM - (y - height):.1f}pt. Split the source page."
                    )
                pdf.setFillColor(PALE)
                pdf.roundRect(LEFT, y - height, TEXT_WIDTH, height, 5, fill=1, stroke=0)
                pdf.setFillColor(INK)
                pdf.setFont("Courier", CODE_SIZE)
                baseline = y - 12
                for row in rows:
                    measured = pdfmetrics.stringWidth(row, "Courier", CODE_SIZE)
                    if measured > TEXT_WIDTH - 24 + 0.01:
                        raise ValueError(f"Page {number}: code line too wide: {row}")
                    pdf.drawString(LEFT + 12, baseline, row)
                    baseline -= CODE_LEADING
                y -= height + 9
            else:
                content = inline(value)
                if kind == "bullet":
                    content = "&#8226; " + content
                paragraph = Paragraph(content, theme[kind])
                width, height = paragraph.wrap(TEXT_WIDTH, HEIGHT)
                if width > TEXT_WIDTH + 0.01 or y - height < BOTTOM:
                    raise ValueError(
                        f"Page {number}: {kind} exceeds content area "
                        f"(remaining {y - BOTTOM:.1f}pt; needs {height:.1f}pt): {value[:60]}"
                    )
                # Prose uses Paragraph wrapping; check any unbreakable word too.
                for word in re.sub(r"[`*]", "", value).split():
                    if pdfmetrics.stringWidth(word, "Helvetica", 10.3) > TEXT_WIDTH:
                        raise ValueError(f"Page {number}: unbreakable word: {word}")
                paragraph.drawOn(pdf, LEFT, y - height)
                y -= height + (11 if kind.startswith("h") else 7)
            measured_blocks += 1
        pdf.setStrokeColor(colors.HexColor("#DED6EB"))
        pdf.line(LEFT, 40, WIDTH - RIGHT, 40)
        pdf.setFillColor(MUTED)
        pdf.setFont("Helvetica", 8)
        pdf.drawString(LEFT, 27, "Nikhil's SwiftUI practice  |  iOS 16+")
        pdf.drawRightString(WIDTH - RIGHT, 27, f"{number} / {len(pages)}")
        pdf.showPage()
    pdf.save()
    if not output.read_bytes().startswith(b"%PDF-"):
        raise ValueError("Output does not have a PDF signature")
    return {
        "pages": len(pages),
        "measured_blocks": measured_blocks,
        "source_code_lines": code_lines,
        "visual_wraps": wrapped_lines,
        "overflow_errors": 0,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()
    stats = render(args.source, args.output)
    print(f"Generated {args.output}")
    print("Layout verification: " + ", ".join(f"{k}={v}" for k, v in stats.items()))


if __name__ == "__main__":
    main()
