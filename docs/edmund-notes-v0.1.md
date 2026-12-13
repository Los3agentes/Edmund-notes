# Edmund Notes v0.1

Document-first native Markdown editor. Preserve upstream functionality and Apache-2.0 notices.

## Acceptance criteria
- Default to Reading View on opening documents, with configurable preference.
- Fix excessive editor top whitespace: compare identical documents in reading and editing modes, preserving Markdown heading spacing and scroll position.
- Glass CHROMA: deep blacks, grayscale, restrained native glass; reuse existing theme infrastructure; preserve other themes and allow customization.
- Organize settings into comprehensible General, Editor, Reading, Appearance, Files, Hotkeys and Advanced groups where supported.
- Folder sidebar experimental and OFF by default. No enumeration, watchers, indexing or background tasks when disabled. When enabled, enumerate immediate children only on demand. No global content search in this version.
- Preserve direct file opening, original Markdown bytes when unchanged, and native performance.
- Independent app name and bundle identifier; avoid upstream automatic updates replacing fork builds.
- Build on macOS GitHub Actions, package app in DMG, upload as artifact. No distribution signing credentials assumed.

## Verification
Compare cold launch, idle CPU/memory and document open against upstream on Apple Silicon. Test empty file, heading, plain paragraph, large document, mode switch, and sidebar disabled. Verify original file unchanged without edits. Compile and smoke-test before release.

Status: specification only; implementation and measurements pending.
