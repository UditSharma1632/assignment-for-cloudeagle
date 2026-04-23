import sys
from pypdf import PdfReader

def extract_and_save(pdf_path, txt_path):
    try:
        reader = PdfReader(pdf_path)
        text = ""
        for page in reader.pages:
            text += page.extract_text() + "\n"
        with open(txt_path, "w") as f:
            f.write(text)
        print(f"Successfully extracted {pdf_path} to {txt_path}")
    except Exception as e:
        print(f"Error extracting {pdf_path}: {e}")

extract_and_save("/Users/uditsharma/Downloads/DevOps Assignment.pdf", "assignment.txt")
extract_and_save("/Users/uditsharma/Downloads/JD- DevOps Engineer.pdf", "jd.txt")
