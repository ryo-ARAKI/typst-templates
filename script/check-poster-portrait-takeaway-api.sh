#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/poster-portrait-takeaway-api-check.XXXXXX")"
tmp_dir="$(cd "$tmp_dir" && pwd -P)"
printf 'Artifacts: %s\n' "$tmp_dir"
cd "$repo_root"

compile_repo_doc() {
  local input="$1"
  local output="$2"
  typst compile --root "$repo_root" "$input" "$output"
}

compile_tmp_case() {
  local input="$1"
  local output="$2"
  typst compile --root / "$input" "$output"
}

write_case() {
  local path="$1"
  local body="$2"
  printf '%s\n' "$body" > "$path"
}

expect_fail() {
  local name="$1"
  local input="$2"
  local expected="$3"
  local output="$tmp_dir/$name.pdf"
  local stderr="$tmp_dir/$name.err"

  if compile_tmp_case "$input" "$output" 2> "$stderr"; then
    printf 'expected %s to fail, but it compiled\n' "$name" >&2
    printf '%s stderr:\n' "$name" >&2
    cat "$stderr" >&2
    exit 1
  fi

  # Match the actual diagnostic, not source excerpts or stack frames.
  if ! rg '^error:' "$stderr" | rg -- "$expected" > /dev/null; then
    printf 'expected %s error diagnostic to match: %s\n' "$name" "$expected" >&2
    printf '%s stderr:\n' "$name" >&2
    cat "$stderr" >&2
    exit 1
  fi
}

# Each case varies only the arguments relevant to that contract.
write_layout_case() {
  local name="$1" options="$2"
  cat > "$tmp_dir/$name.typ" <<EOF
#import "$repo_root/lib/presets/poster.typ": *
#show: poster-portrait-takeaway-theme.with(config: (
  text-font: "Noto Sans CJK JP", title: [*API Check*], venue: [API Check],
  authors: ((name: [Ryo Araki], affiliation: [Typst Templates]),),
))
#let upper-row = (title: [Upper], figure: [Upper figure], note: [Upper note], figure-side: left)
#let lower-row = (title: [Lower], figure: [Lower figure], note: [Lower note], figure-side: right)
#let options = (
  headline-takeaway: [Headline], headline-detail: [Detail],
  sections: (upper-row, lower-row),
  conclusion-takeaway: [Conclusion], conclusion-detail: [Detail],
)
#poster-portrait-takeaway(..(options + ($options,)))
EOF
}

write_layout_case valid-theme 'theme: "wine"'
write_layout_case valid-palette '
  palette: (structure: red),
  title-style: (
    height: 7%,
    title-size: 84pt,
    author-size: 44pt,
    author-email-size: 34pt,
    author-offset: -1.7cm,
    logo-gutter: 1cm,
  ),
  footer-style: (
    height: 2%,
    text-size: 30pt,
    gutter: 0.8cm,
  ),
  note-style: (
    text-size: 34pt,
    leading: 0.72em,
    list-spacing: 0.60em,
  ),
  sections: (
    (
      title: [First],
      figure: [First figure],
      note: [
        #context { assert.eq(text.size, 42pt); assert.eq(par.leading, 0.72em); assert.eq(list.spacing, 0.70em) }
        - First list item wraps safely across lines.
        - First list item uses section-level note spacing.
      ],
      note-style: (text-size: 42pt, list-spacing: 0.70em,),
      figure-width: 1fr,
      note-width: 1fr,
    ),
    (
      title: [Second],
      figure: [Second figure],
      note: [
        #context { assert.eq(text.size, 34pt); assert.eq(par.leading, 0.72em); assert.eq(list.spacing, 0.60em) }
        - Second list item wraps safely across lines.
        - Second list item uses top-level note spacing.
      ],
      figure-width: 1.2fr,
      note-width: 0.8fr,
    ),
    (
      title: [Third],
      figure: [Third figure],
      note: [
        - Third list item wraps safely across lines.
        - Third list item uses top-level note spacing.
      ],
    ),
  ),
  figure-heights: (1fr, 1.2fr, 0.8fr)'

write_layout_case invalid-theme-palette 'theme: "wine", palette: (structure: red)'
write_layout_case invalid-one-section 'sections: (upper-row,)'
write_layout_case invalid-figure-heights-length 'figure-heights: (1fr, 1fr, 1fr)'
write_layout_case invalid-missing-figure 'sections: ((note: [Note],), lower-row)'
write_layout_case invalid-figure-side 'sections: (upper-row + (figure-side: top), lower-row)'
write_layout_case invalid-title-style-key 'title-style: (padding: 1cm)'
write_layout_case invalid-note-style-key 'note-style: (padding: 1cm)'
write_layout_case invalid-section-note-style-key \
  'sections: (upper-row + (note-style: (padding: 1cm)), lower-row)'
for value in missing auto none empty; do
  case "$value" in
    missing) note_arg='' ;;
    auto|none) note_arg="note: $value," ;;
    empty) note_arg='note: [],' ;;
  esac
  write_layout_case "invalid-note-$value" "sections: ((figure: [Figure], $note_arg), lower-row)"
done

# Minimal rendered content also distinguishes the figure heading from note text.
write_case "$tmp_dir/note-content.typ" "
#import \"$repo_root/lib/presets/poster.typ\": *
#set page(width: 30cm, height: 12cm, margin: 1cm)
#poster-portrait-figure-row((title: [FigureHeading], figure: [FigureBody], note: [NoteBody]), poster-portrait-takeaway-palette())
"

# One citation fixture combines equivalent formatting, multiline values and nesting.
cat > "$tmp_dir/citation-formats.bib" <<'BIB'
% Leading comments must not become entries: @article{ignored, year={2000}}
@article{lines,
  author = {Jane Smith and John Doe},
  % Field comments end at the newline even with a brace and trailing backslash } \
  title = {A {Nested {Title}}, with punctuation},
  journal = {Journal of Fluid Mechanics},
  volume = {42},
  year = {2024}
}
@article{compact, author={Jane Smith and John Doe}, title="A {Nested {Title}}, with punctuation", journal={Journal of Fluid Mechanics}, volume={42}, year={2024}}
@article{multiline,
  author = {Jane Smith
    and John Doe},
  title = {A {Nested
    {Title}}, with punctuation},
  journal = "Journal of
    Fluid Mechanics",
  volume = 42, year = {2024}}
@article{no-volume, author={Jane Smith}, title={Test}, journal={Journal of Fluid Mechanics}, year={2024}}
BIB

write_case "$tmp_dir/valid-bibliography-comments.typ" "
#import \"$repo_root/lib/presets/poster.typ\": *
#import \"$repo_root/lib/components/poster-citations.typ\": poster-citation-entry
#let existing = \"$repo_root/examples/biblio.bib\"
#let formats = path(\"citation-formats.bib\")
#assert(poster-citation-entry(\"Tanogami2024_information\", existing) != none)
#assert.eq(poster-citation-entry(\"ignored\", formats), none)
#let expected = (
  kind: \"article\", author: \"Jane Smith and John Doe\",
  title: \"A {Nested {Title}}, with punctuation\",
  journal: \"Journal of Fluid Mechanics\", volume: \"42\", year: \"2024\",
)
#for key in (\"lines\", \"compact\", \"multiline\") {
  assert.eq(poster-citation-entry(key, formats), expected)
}
#show: poster-portrait-takeaway-theme.with(config: (
  bibliography: formats, text-font: (\"Cabin\", \"Noto Sans CJK JP\"),
))
#set text(size: 12pt, font: \"Libertinus Serif\", lang: \"en\")
#set heading(numbering: \"1\")
= Citation formats <ordinary-label>
@ordinary-label

@lines / #poster-cite(\"lines\")

@compact / #poster-cite(\"compact\")

@multiline / #poster-cite(\"multiline\")

@no-volume

#poster-cite(\"Frisch1995_turbulence\", config: (bibliography: existing,))

#poster-cite(\"Araki2023_temporal\", config: (bibliography: existing,))

// The theme registers the source once for Typst's native bibliography checks.
#context assert.eq(query(bibliography).len(), 1)
"

write_case "$tmp_dir/missing-citation.typ" "
#import \"$repo_root/lib/presets/poster.typ\": poster-cite
#poster-cite(\"absent\", config: (bibliography: path(\"citation-formats.bib\"),))
"

compile_repo_doc "examples/poster-portrait-takeaway.typ" "$tmp_dir/example.pdf"
compile_repo_doc "starters/poster-portrait-takeaway.typ" "$tmp_dir/starter.pdf"
compile_tmp_case "$tmp_dir/valid-bibliography-comments.typ" "$tmp_dir/valid-bibliography-comments.pdf"
citation_text="$tmp_dir/valid-bibliography-comments.txt"
pdftotext -layout "$tmp_dir/valid-bibliography-comments.pdf" "$citation_text"
short_citation='Smith and Doe, J. Fluid Mech., 42 (2024)'
if [[ $(rg -Fxc "$short_citation / $short_citation" "$citation_text") != 3 ]] ||
   ! rg -Fxq 'Smith, J. Fluid Mech. (2024)' "$citation_text" ||
   ! rg -Fxq 'Section 1' "$citation_text"; then
  printf 'unexpected short citations or section reference: %s\n' "$citation_text" >&2
  exit 1
fi
compile_tmp_case "$tmp_dir/valid-theme.typ" "$tmp_dir/valid-theme.pdf"
compile_tmp_case "$tmp_dir/valid-palette.typ" "$tmp_dir/valid-palette.pdf"

expect_fail "missing-citation" "$tmp_dir/missing-citation.typ" 'poster-cite: entry not found.*absent.*citation-formats.bib'
expect_fail "invalid-theme-palette" "$tmp_dir/invalid-theme-palette.typ" "specify either theme or palette"
expect_fail "invalid-one-section" "$tmp_dir/invalid-one-section.typ" "sections must contain at least two items"
expect_fail "invalid-figure-heights-length" "$tmp_dir/invalid-figure-heights-length.typ" "figure-heights length must match sections length"
expect_fail "invalid-missing-figure" "$tmp_dir/invalid-missing-figure.typ" "sections.*figure is required"
expect_fail "invalid-figure-side" "$tmp_dir/invalid-figure-side.typ" 'figure-side must be `left` or `right`'
expect_fail "invalid-title-style-key" "$tmp_dir/invalid-title-style-key.typ" "unknown title-style key"
expect_fail "invalid-section-note-style-key" "$tmp_dir/invalid-section-note-style-key.typ" "unknown sections.*note-style key"

for value in missing auto none empty; do
  expect_fail "invalid-note-$value" "$tmp_dir/invalid-note-$value.typ" 'sections.at\(0\).note is required'
done
expect_fail "invalid-note-style-key" "$tmp_dir/invalid-note-style-key.typ" 'unknown note-style key'
compile_tmp_case "$tmp_dir/note-content.typ" "$tmp_dir/note-content.pdf"
pdftotext -layout "$tmp_dir/note-content.pdf" "$tmp_dir/note-content.txt"
for word in FigureHeading FigureBody NoteBody; do
  [[ $(grep -o "$word" "$tmp_dir/note-content.txt" | wc -l) -eq 1 ]]
done
if rg -q 'Guide' "$tmp_dir/note-content.txt"; then
  printf 'unexpected generated note heading\n' >&2
  exit 1
fi
