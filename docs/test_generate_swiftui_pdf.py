"""Targeted workbook checks: python -m unittest discover -s docs -p "test_*.py".

Requires the same reportlab dependency as the generator. Tests do not compile
Swift; run the examples separately in a SwiftUI target in Xcode on a Mac.
"""

import tempfile
import unittest
from pathlib import Path

import generate_swiftui_pdf as book


class WorkbookTests(unittest.TestCase):
    def test_workbook_is_measured_and_reproducible(self):
        with tempfile.TemporaryDirectory(prefix="swiftui-workbook-") as folder:
            first = Path(folder) / "first.pdf"
            second = Path(folder) / "second.pdf"
            stats = book.render(book.DEFAULT_SOURCE, first)
            self.assertEqual(stats["pages"], 19)
            self.assertEqual(stats["overflow_errors"], 0)
            self.assertGreater(stats["source_code_lines"], 300)
            self.assertGreater(stats["measured_blocks"], 150)
            book.render(book.DEFAULT_SOURCE, second)
            self.assertTrue(first.read_bytes().startswith(b"%PDF-"))
            self.assertEqual(first.read_bytes(), second.read_bytes())

    def test_long_code_wraps_within_measured_width(self):
        width = book.TEXT_WIDTH - 24
        rows = book.wrapped_code(["    " + "a" * 240, "let title = \"Swift\""], width)
        self.assertGreater(len(rows), 2)
        self.assertTrue(any(row.startswith("> ") for row in rows))
        for row in rows:
            self.assertLessEqual(
                book.pdfmetrics.stringWidth(row, "Courier", book.CODE_SIZE), width
            )

    def test_overflow_is_rejected(self):
        with tempfile.TemporaryDirectory(prefix="swiftui-overflow-") as folder:
            source = Path(folder) / "overflow.md"
            source.write_text("```swift\n" + "Text(\"Test\")\n" * 100 + "```\n")
            with self.assertRaisesRegex(ValueError, "exceeds content area"):
                book.render(source, Path(folder) / "overflow.pdf")

    def test_unclosed_code_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "Unclosed code fence"):
            list(book.blocks("```swift\nlet count = 0"))

    def test_required_instruction_is_in_source(self):
        source = book.DEFAULT_SOURCE.read_text(encoding="utf-8")
        for topic in (
            "SkillBadge", "ProfileHeader", "@Binding", "$isFavorite",
            "let id = UUID()", "ForEach(topics)", "TextField", "Toggle",
            "Stepper", "NavigationStack", "NavigationLink",
            r"@Environment(\.dismiss)", "Answers · Chapter 4",
            "Answers · Chapter 5", "Answers · Chapter 6", "iOS 15.1",
        ):
            with self.subTest(topic=topic):
                self.assertIn(topic, source)


if __name__ == "__main__":
    unittest.main()
