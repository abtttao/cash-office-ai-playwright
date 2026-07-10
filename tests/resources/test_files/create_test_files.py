"""
Generate wrong-file-type test assets for TC_RB_VAL_006.
Run once from the project root or from this directory:
    python tests/resources/test_files/create_test_files.py

Each file is a minimal but structurally valid file of its type — just the wrong
type for the Remaining Balance import, which only accepts .xlsx.
"""
import os
import zipfile

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))


def _write(filename, data, mode="wb"):
    path = os.path.join(OUTPUT_DIR, filename)
    with open(path, mode) as f:
        f.write(data)
    print(f"  Created: {filename}")
    return path


def create_pdf():
    # Minimal valid single-page PDF 1.4
    content = (
        b"%PDF-1.4\n"
        b"1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n"
        b"2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n"
        b"3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]>>endobj\n"
        b"xref\n0 4\n"
        b"0000000000 65535 f \n"
        b"0000000009 00000 n \n"
        b"0000000058 00000 n \n"
        b"0000000115 00000 n \n"
        b"trailer<</Size 4/Root 1 0 R>>\nstartxref\n190\n%%EOF\n"
    )
    _write("wrong_file_type.pdf", content)


def create_csv():
    content = (
        "supplier_site,store_number,cost_center,store_type,effective_date,fixed_float\n"
        "WF-PATTAYA,5004,10054,HYPERMARKET,23-JUL-26,1000000.13\n"
    )
    _write("wrong_file_type.csv", content, mode="w")


def create_docx():
    # DOCX is a ZIP archive — minimal structure (Word 2007+)
    path = os.path.join(OUTPUT_DIR, "wrong_file_type.docx")
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr(
            "[Content_Types].xml",
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/word/document.xml"'
            ' ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
            "</Types>",
        )
        zf.writestr(
            "_rels/.rels",
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1"'
            ' Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"'
            ' Target="word/document.xml"/>'
            "</Relationships>",
        )
        zf.writestr(
            "word/_rels/document.xml.rels",
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            "</Relationships>",
        )
        zf.writestr(
            "word/document.xml",
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
            "<w:body><w:p><w:r><w:t>Wrong file type test — TC_RB_VAL_006</w:t></w:r></w:p></w:body>"
            "</w:document>",
        )
    print(f"  Created: wrong_file_type.docx")


def create_png():
    # Minimal 1×1 white pixel PNG (valid signature + IHDR + IDAT + IEND)
    png_bytes = bytes([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,   # PNG signature
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,   # IHDR length + marker
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,   # 1×1 dimensions
        0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,   # 8-bit RGB, CRC start
        0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41,   # IDAT length + marker
        0x54, 0x08, 0xD7, 0x63, 0xF8, 0xCF, 0xC0, 0x00,
        0x00, 0x00, 0x02, 0x00, 0x01, 0xE2, 0x21, 0xBC,
        0x33, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,   # IEND
        0x44, 0xAE, 0x42, 0x60, 0x82,
    ])
    _write("wrong_file_type.png", png_bytes)


def create_jpg():
    # Minimal valid 1×1 JPEG
    jpg_bytes = bytes([
        0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
        0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00,
        0xFF, 0xDB, 0x00, 0x43, 0x00,
        0x08, 0x06, 0x06, 0x07, 0x06, 0x05, 0x08, 0x07, 0x07, 0x07, 0x09, 0x09,
        0x08, 0x0A, 0x0C, 0x14, 0x0D, 0x0C, 0x0B, 0x0B, 0x0C, 0x19, 0x12, 0x13,
        0x0F, 0x14, 0x1D, 0x1A, 0x1F, 0x1E, 0x1D, 0x1A, 0x1C, 0x1C, 0x20, 0x24,
        0x2E, 0x27, 0x20, 0x22, 0x2C, 0x23, 0x1C, 0x1C, 0x28, 0x37, 0x29, 0x2C,
        0x30, 0x31, 0x34, 0x34, 0x34, 0x1F, 0x27, 0x39, 0x3D, 0x38, 0x32, 0x3C,
        0x2E, 0x33, 0x34, 0x32,
        0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01, 0x11, 0x00,
        0xFF, 0xC4, 0x00, 0x1F, 0x00, 0x00, 0x01, 0x05, 0x01, 0x01, 0x01, 0x01,
        0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x02,
        0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B,
        0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00,
        0xFB, 0xD7, 0xFF, 0xD9,
    ])
    _write("wrong_file_type.jpg", jpg_bytes)


def create_zip():
    path = os.path.join(OUTPUT_DIR, "wrong_file_type.zip")
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr(
            "contents.txt",
            "Wrong file type test — TC_RB_VAL_006\nThis ZIP should be rejected by Remaining Balance import.\n",
        )
    print(f"  Created: wrong_file_type.zip")


def create_xml():
    content = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        "<remaining_balance>\n"
        "  <record>\n"
        "    <supplier_site>WF-PATTAYA</supplier_site>\n"
        "    <store_number>5004</store_number>\n"
        "    <cost_center>10054</cost_center>\n"
        "    <effective_date>23-JUL-26</effective_date>\n"
        "    <fixed_float>1000000.13</fixed_float>\n"
        "  </record>\n"
        "</remaining_balance>\n"
    )
    _write("wrong_file_type.xml", content, mode="w")


if __name__ == "__main__":
    print(f"Output directory: {OUTPUT_DIR}\n")
    create_pdf()
    create_csv()
    create_docx()
    create_png()
    create_jpg()
    create_zip()
    create_xml()
    print("\nDone — 7 test files created.")
