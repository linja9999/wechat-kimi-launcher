#!/usr/bin/env python3
"""Extract text from Office documents and PDFs."""
import sys
import os


def extract_pptx(path):
    from pptx import Presentation
    prs = Presentation(path)
    lines = []
    for i, slide in enumerate(prs.slides, 1):
        lines.append(f"--- Slide {i} ---")
        for shape in slide.shapes:
            if hasattr(shape, "text") and shape.text.strip():
                lines.append(shape.text.strip())
        lines.append("")
    return "\n".join(lines)


def extract_docx(path):
    from docx import Document
    doc = Document(path)
    lines = []
    for para in doc.paragraphs:
        if para.text.strip():
            lines.append(para.text.strip())
    for table in doc.tables:
        lines.append("\n[Table]")
        for row in table.rows:
            row_text = [cell.text.strip() for cell in row.cells]
            lines.append("\t".join(row_text))
    return "\n".join(lines)


def extract_xlsx(path):
    from openpyxl import load_workbook
    wb = load_workbook(path, data_only=True)
    lines = []
    for sheet_name in wb.sheetnames:
        lines.append(f"--- Sheet: {sheet_name} ---")
        ws = wb[sheet_name]
        for row in ws.iter_rows(values_only=True):
            row_text = [str(cell) if cell is not None else "" for cell in row]
            if any(row_text):
                lines.append("\t".join(row_text))
        lines.append("")
    return "\n".join(lines)


def extract_pdf(path):
    from PyPDF2 import PdfReader
    reader = PdfReader(path)
    lines = []
    for i, page in enumerate(reader.pages, 1):
        text = page.extract_text()
        if text and text.strip():
            lines.append(f"--- Page {i} ---")
            lines.append(text.strip())
            lines.append("")
    return "\n".join(lines)


EXTRACTORS = {
    ".pptx": extract_pptx,
    ".docx": extract_docx,
    ".xlsx": extract_xlsx,
    ".pdf":  extract_pdf,
}


def main():
    if len(sys.argv) < 2:
        print("Usage: extract_doc_text.py <file>", file=sys.stderr)
        sys.exit(1)

    path = sys.argv[1]
    ext = os.path.splitext(path)[1].lower()

    extractor = EXTRACTORS.get(ext)
    if not extractor:
        print(f"Unsupported format: {ext}", file=sys.stderr)
        sys.exit(1)

    try:
        text = extractor(path)
        out_path = path + ".extracted.txt"
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(text)
        print(out_path)
    except Exception as e:
        print(f"Extraction failed: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
