# Document import pipeline — current status

## Implemented in this branch
- `scripts/document_text_importer.gd` accepts already-extracted text from a future platform adapter.
- It normalizes line endings and surrounding whitespace while preserving paragraph breaks.
- It rejects empty titles/text, unknown source types, missing stores, and text above 200,000 characters.
- It saves the imported text as a note in the currently selected Online or Offline teacher store, with a source tag.
- `tests/test_document_text_importer.gd` covers normalization, validation, source tagging, and store integration.

## Not implemented yet
This is **not** PDF/photo import and it does not perform OCR. There is no Android file picker, PDF renderer/parser, or OCR engine connected yet.

## Verified implementation direction
- Use Android's Storage Access Framework document picker to let the user choose a PDF or image without broad storage permissions.
- Render PDF pages locally using Android `PdfRenderer`; pass page bitmaps to text recognition.
- Use Google ML Kit Text Recognition v2 with the **bundled Devanagari recognizer** for Hindi and the Latin recognizer for English. Bundled models avoid a first-run model download; the tradeoff is a larger APK. Recognition runs on-device, so no paid API or upload of document content is needed.
- Bridge Android APIs into Godot 4.5 through a Godot Android plugin v2 (Gradle). Godot's plugin system requires an Android library and Gradle-based Android export.
- Keep OCR text reviewable before saving. OCR can misread handwriting, low-quality scans, tables, and mixed scripts; never treat extracted text as guaranteed correct.

## Next engineering stage
Build and test the Android plugin that provides file selection, PDF page rendering, and ML Kit OCR callbacks. Then connect its returned text to `DocumentTextImporter.import_text()`. An Android export build and real-device test are required before claiming end-to-end import works.
