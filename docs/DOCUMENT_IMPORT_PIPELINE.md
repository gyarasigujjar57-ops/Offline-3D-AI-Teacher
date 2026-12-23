# Document import pipeline — current status

## Implemented in source
- `document_importer/` contains a Godot Android plugin v2 module.
- The Android bridge requests a single PDF, image, or TXT file through Android's Storage Access Framework. It does not request broad storage access.
- TXT files are read as UTF-8. PDFs are rendered page-by-page with Android `PdfRenderer`; images and rendered pages are processed on-device by bundled ML Kit Latin and Devanagari text recognizers.
- Import limits currently enforced by the Android bridge: 20 MB per source file, 40 PDF pages, 2,200 px maximum image edge, and 200,000 extracted characters.
- Temporary PDF/image copies are removed from the app cache after processing.
- The Godot-side adapter emits start/completed/failed signals. The Teacher Hub connects extracted text to an editable review field; it is not saved until the user presses the save button.
- `DocumentTextImporter.import_text()` normalizes and validates reviewed text, then stores it in the currently selected Online or Offline teacher's separate note store.

## Verification status
- Godot headless validation previously passed for the model, offline retrieval, teacher note isolation and document text importer core.
- The first Android plugin CI compile exposed nullable Android Activity access. The code now guards Activity access through `requireActivity()`; the follow-up Android build is pending.
- An Android AAR compile is not an APK export. No end-to-end Android export or real-device OCR test has been completed yet.
- The generated AARs are CI artifacts; they are not yet checked into the repository. Android export needs the matching AAR in `addons/document_importer/bin/{debug,release}`.

## Known OCR limitations
- OCR can misread handwriting, low-quality scans, rotated pages, tables, columns, equations and mixed Hindi/English text. Users must review extracted text before saving.
- Scanned PDF pages are OCRed; this module does not currently preserve PDF layout or extract selectable PDF text separately.
- Large PDFs are intentionally rejected above 40 pages; files above 20 MB are rejected.
- This module does not upload document content or call a paid API. The recognizers are bundled so first-run OCR does not depend on downloading a recognition model.

## Next engineering stage
1. Get both debug and release AAR compilation green in CI.
2. Verify the Android plugin is packaged in a Godot Android export, then build an APK.
3. Test selecting TXT, PDF and image files on a physical Android device, including Hindi and English examples.
4. Fix any plugin registration, packaging, permission, OCR or memory issues found in those tests before calling import complete.
