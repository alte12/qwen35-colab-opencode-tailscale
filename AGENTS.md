# Workspace Guidelines — Qwen3.5-35B-A3B (Vision + Coding)

This folder is connected directly to `colab-qwen35/Qwen3.5-35B-A3B` over Tailscale (`65536` context).

## Batch Image / Document Data Extraction
- **Save incrementally:** For more than 3 images, append each extracted record immediately to a temporary UTF-8 CSV/JSONL file (`utf-8-sig`) right after reading each image, then build the final `.xlsx` with a short Python script (`openpyxl`/`pandas`). That way no progress is lost if a session compacts or stops.
- **Keep batches small:** Process images in groups of 3–5 per turn to stay well under the context limit and keep responses fast.
- **Verbatim OCR:** Preserve exact spelling, accents, non-Latin scripts, identifiers, serial numbers, dates, and amounts. Write `[UNCLEAR]` instead of guessing illegible characters.
- **Scanned PDFs:** Render PDF pages to PNG (`~1500 px` wide) with `pymupdf` (`fitz`) before reading them with vision.
