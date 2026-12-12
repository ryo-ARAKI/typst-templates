# Dependencies

## Core Packages

- `@preview/js:0.1.3`
  Used for Japanese document layout and title helpers in `document`.
- `@preview/touying:0.7.4`
  Used for slide theming and slide utilities in `slide`.
- `@preview/peace-of-posters:0.6.0`
  Used for poster layout primitives in `poster`.

## Shared Packages

- `@preview/cjk-spacer:0.2.1`
  Automatic spacing between CJK and Latin text in all presets.
- `@preview/pinit:0.2.2`
  Equation annotation pins and arrows. The slide and poster adapters export these helpers. The document example imports them explicitly.
- `@preview/physica:0.9.8`
  Physics-oriented math shortcuts used in examples.
- `@preview/cetz:0.5.2`
  Drawing utilities and axis-label overlays shared by all three presets.
- `@preview/showybox:2.0.4`
  Highlight boxes for slide and poster callouts.

## Support Packages

- `@preview/theorion:0.6.0`
  Theorem and callout primitives exposed through the poster adapter.
- `@preview/fletcher:0.5.8`
  Diagram primitives for poster figures.
- `@preview/unify:0.8.1`
  Unit-aware helpers for documents.
- `@preview/roremu:0.1.0`
  Dummy Japanese text for documents.

## Built-in Bibliography

- Document sources use Typst's built-in `cite` and `bibliography`. The document starter and example specify `style: "harvard-cite-them-right"` and `full: true` at the call site.
- Both A0 themes register a configured BibTeX file with Typst. Their compact inline format uses literal fields and the local journal abbreviation table.
- See the [document bibliography examples](../README.md#document-の参考文献) for citation styles and path resolution.

## Optional Command-Line Tools

- `pdfpc`
  Optional presenter view for PDFs that have matching `.pdfpc` metadata.
- `polylux2pdfpc`
  Optional legacy workflow tool for Polylux-style presenter metadata; Touying 0.7.4 exposes pdfpc metadata that can be exported with `typst eval`.
- `touying-exporter`
  Optional external exporter for PPTX and HTML slide outputs.

These tools are not Typst package imports, and they are not required for normal `slide` compilation.

## Update Guidance

- Check `lib/adapters` first when a package update breaks compilation.
- Keep `lib/core` free from package-specific APIs where possible.
- Verify the consuming presets and their re-exports when an adapter changes.
- Keep author input validation in `lib/core/metadata.typ` and author display in the relevant preset or adapter.
