#import "@preview/cjk-spacer:0.2.1": cjk-spacer
#import "../core/config.typ": poster-config
#import "../components/aligned-list.typ": aligned-enum, aligned-items
#import "../components/poster-citations.typ": poster-short-citation
#import "../adapters/peace-of-posters.typ": *
#import "../core/tokens.typ": colors

#let poster-runtime-config = state("poster-runtime-config", poster-config())
#let _current-poster-config(config) = {
  if config == none { poster-runtime-config.get() } else { poster-config(overrides: config) }
}

#let poster-column-title-spacing = 5%
#let poster-portrait-spacing = 1.0cm
#let poster-portrait-ink = rgb("#172033")
#let poster-portrait-default-logo-width = 24%
#let poster-portrait-default-theme = "default"
#let poster-portrait-base-palette = (
  structure: colors.at("structure"),
  accent: colors.at("accent"),
  example: colors.at("example"),
  heading: colors.at("navy"),
  ink: poster-portrait-ink,
  panel-fill: colors.at("structure").lighten(78%),
  headline-fill: colors.at("structure"),
  conclusion-fill: colors.at("navy"),
)
#let poster-portrait-named-palettes = (
  "default": poster-portrait-base-palette,
  "solarized-magenta": (
    structure: rgb("#d33682"),
    accent: rgb("#b58900"),
    example: rgb("#6c71c4"),
    heading: rgb("#5a1739"),
    ink: rgb("#172033"),
    panel-fill: rgb("#f4dce8"),
    headline-fill: rgb("#d33682"),
    conclusion-fill: rgb("#5a1739"),
  ),
  wine: (
    structure: rgb("#8f2d56"),
    accent: rgb("#d4a017"),
    example: rgb("#6f4e7c"),
    heading: rgb("#4a1d2f"),
    ink: rgb("#24141c"),
    panel-fill: rgb("#f7d9e6"),
    headline-fill: rgb("#8f2d56"),
    conclusion-fill: rgb("#4a1d2f"),
  ),
  "brewer-dark2-magenta": (
    structure: rgb("#6f64b5"),
    accent: rgb("#e7298a"),
    example: rgb("#d95f02"),
    heading: rgb("#30295f"),
    ink: rgb("#202124"),
    panel-fill: rgb("#e5e2f2"),
    headline-fill: rgb("#6f64b5"),
    conclusion-fill: rgb("#30295f"),
  ),
)

#let poster-portrait-takeaway-theme-error(message) = panic("poster-portrait-takeaway: " + message)

#let poster-portrait-title-style-defaults = (
  height: 5.8%,
  title-size: 92pt,
  author-size: 50pt,
  author-email-size: 40pt,
  author-offset: -2.4cm,
  logo-gutter: 1cm,
)
#let poster-portrait-footer-style-defaults = (
  height: 1.4%,
  text-size: 32pt,
  gutter: 1cm,
)
#let poster-portrait-note-style-defaults = (
  text-size: 40pt,
  leading: 0.70em,
  list-spacing: 0.60em,
)

#let poster-portrait-takeaway-palette(theme: auto, overrides: (:)) = {
  if type(overrides) != dictionary {
    poster-portrait-takeaway-theme-error("overrides must be a dictionary")
  }
  let name = if theme == auto { poster-portrait-default-theme } else { theme }
  if type(name) != str {
    poster-portrait-takeaway-theme-error("theme must be auto or a string")
  }
  let palette = poster-portrait-named-palettes.at(name, default: none)
  if palette == none {
    poster-portrait-takeaway-theme-error("unknown theme `" + name + "`")
  }
  palette + overrides
}

#let poster-portrait-resolve-palette(theme, palette) = {
  if palette != auto and theme != auto {
    poster-portrait-takeaway-theme-error("specify either theme or palette, not both")
  }
  if palette == auto {
    poster-portrait-takeaway-palette(theme: theme)
  } else if type(palette) == dictionary {
    poster-portrait-takeaway-palette(overrides: palette)
  } else {
    poster-portrait-takeaway-theme-error("palette must be auto or a dictionary")
  }
}

#let poster-portrait-resolve-style(style, defaults, name) = {
  if type(style) != dictionary {
    poster-portrait-takeaway-theme-error(name + " must be a dictionary")
  }
  let unknown = style.keys().filter(key => not defaults.keys().contains(key))
  if unknown.len() > 0 {
    poster-portrait-takeaway-theme-error("unknown " + name + " key `" + unknown.at(0) + "`")
  }
  defaults + style
}

#let poster-logo-strip(..logos, gap: 0.4em, widths: none) = {
  let items = logos.pos()
  let columns = if widths != none and type(widths) == array and widths.len() == items.len() {
    widths
  } else {
    items.map(_ => 1fr)
  }
  if items.len() == 0 {
    []
  } else if items.len() == 1 {
    box(width: 100%)[
      #set image(width: 100%)
      #align(center + horizon, items.at(0))
    ]
  } else {
    grid(
      columns: columns,
      gutter: gap,
      ..items.map(item => grid.cell(align: center + horizon)[
        #box(width: 100%)[
          #set image(width: 100%)
          #align(center + horizon, item)
        ]
      ]),
    )
  }
}

#let _poster-body(resolved, body) = {
  set math.accent(dotless: false)
  poster-runtime-config.update(resolved)
  if resolved.bibliography == none {
    body
  } else {
    // Let Typst validate the file and resolve native cites without printing a list.
    hide(bibliography(resolved.bibliography, title: none))
    show ref: it => poster-short-citation(str(it.target), resolved, reference: it)
    body
  }
}

#let poster-cite(key, config: none) = context {
  poster-short-citation(key, _current-poster-config(config))
}

#let poster-column-theme(body, config: none) = {
  let resolved = poster-config(overrides: config)
  show: cjk-spacer
  set page("a0", margin: 1cm)
  pop.set-poster-layout(pop.layout-a0)
  pop.set-theme(pop.psi-ch)
  pop.update-theme(
    heading-text-args: (fill: colors.at("navy")),
    body-box-args: (
      inset: (x: 0.4em, y: 0.5em),
      stroke: none,
    ),
    heading-box-args: (
      inset: (x: 0.2em, y: 0.4em),
      stroke: none,
    ),
  )
  set text(size: pop.layout-a0.at("body-size"), font: resolved.at("text-font"))
  set columns(gutter: resolved.at("box-spacing"))
  set block(spacing: resolved.at("box-spacing"))
  pop.update-poster-layout(
    spacing: resolved.at("box-spacing"),
    subtitle-size: 14pt,
  )
  _poster-body(resolved, body)
}

#let poster-portrait-takeaway-theme(body, config: none) = {
  let resolved = poster-config(overrides: config)
  show: cjk-spacer
  set page("a0", margin: 1.2cm)
  set text(size: 40pt, font: resolved.at("text-font"), fill: poster-portrait-ink)
  set block(spacing: poster-portrait-spacing)
  _poster-body(resolved, body)
}

#let render-poster-authors-inline(authors, author-size: 44pt, email-size: 34pt) = {
  let rendered = authors.map(author => {
    let parts = (author.name, author.affiliation).filter(value => value != [])
    let base = if parts.len() == 0 {
      []
    } else {
      text(size: author-size)[#parts.join($at$)]
    }
    let email = author.email
    if email == [] {
      base
    } else if base == [] {
      text(size: email-size)[#email]
    } else {
      [#base #text(size: email-size)[#email]]
    }
  }).filter(value => value != [])
  rendered.join(" / ", default: [])
}

#let _poster-logo-width(resolved, override, fallback: none) = {
  let width = if override == auto { resolved.logo-relative-width } else { override }
  if width == none { fallback } else { width }
}

#let poster-column-title(config: none, logo: auto, logo-relative-width: auto) = {
  context {
    let resolved = _current-poster-config(config)
    let width = _poster-logo-width(resolved, logo-relative-width)
    pop.title-box(
      resolved.title,
      authors: render-poster-authors-inline(resolved.authors),
      logo: if logo == auto { resolved.logo } else { logo },
      ..if width == none { (:) } else { (
        spacing: poster-column-title-spacing,
        text-relative-width: 100% - poster-column-title-spacing - width,
      ) },
    )
  }
}

#let poster-column-bottom-box(config: none) = {
  context {
    let resolved = _current-poster-config(config)
    pop.bottom-box()[
      #h(1fr)#text(32pt)[#resolved.venue]
    ]
  }
}

#let poster-portrait-compact-title(resolved, palette, logo: auto, logo-relative-width: auto, style: poster-portrait-title-style-defaults) = {
  let logo-content = if logo == auto {
    resolved.logo
  } else {
    logo
  }
  let has-logo = logo-content != [] and logo-content != none
  let logo-width = _poster-logo-width(resolved, logo-relative-width, fallback: poster-portrait-default-logo-width)
  let logo-gutter = style.at("logo-gutter")
  let text-width = 100% - logo-gutter - logo-width
  grid(
    columns: if has-logo { (text-width, logo-width) } else { (1fr,) },
    gutter: logo-gutter,
    align: horizon,
    [
      #text(size: style.at("title-size"), fill: palette.at("heading"), weight: "bold")[#resolved.title]
      #v(style.at("author-offset"))
      #text(fill: palette.at("ink"), weight: "regular")[
        #render-poster-authors-inline(
          resolved.authors,
          author-size: style.at("author-size"),
          email-size: style.at("author-email-size"),
        )
      ]
    ],
    ..if has-logo {
      (align(right + horizon)[#logo-content],)
    } else {
      ()
    },
  )
}

#let poster-portrait-required-content(value, name) = {
  if value == auto or value == none or value == [] {
    poster-portrait-takeaway-theme-error(name + " is required")
  }
  value
}

#let poster-portrait-required-section-content(section, key, section-name) = {
  poster-portrait-required-content(section.at(key, default: auto), section-name + "." + key)
}

#let poster-portrait-band(
  takeaway,
  detail,
  fill: colors.at("structure"),
  takeaway-size: 58pt,
  detail-size: 40pt,
) = {
  block(
    width: 100%,
    height: 100%,
    fill: fill,
    inset: (x: 0.8cm, y: 0.55cm),
    radius: 0pt,
  )[
    #box(width: 100%, height: 100%)[
      #align(left + horizon)[
        #grid(
          columns: (1fr,),
          rows: (auto, auto),
          row-gutter: 1cm,
          text(size: takeaway-size, fill: white, weight: "bold")[#takeaway],
          text(size: detail-size, fill: white.transparentize(20%))[#detail],
        )
      ]
    ]
  ]
}

#let poster-portrait-note-panel(
  body,
  palette,
  fill: auto,
  style: poster-portrait-note-style-defaults,
) = {
  let resolved-fill = if fill == auto { palette.at("panel-fill") } else { fill }
  block(
    width: 100%,
    height: 100%,
    fill: resolved-fill,
    stroke: 2pt + palette.at("structure"),
    inset: (x: 0.55cm, y: 0.45cm),
    radius: 4pt,
  )[
    #box(width: 100%, height: 100%)[
      #text(size: style.at("text-size"), fill: palette.at("ink"))[
        #set par(leading: style.at("leading"))
        #set list(spacing: style.at("list-spacing"))
        #body
      ]
    ]
  ]
}

#let poster-portrait-figure-box(body, palette, title: none) = {
  let figure = box(width: 100%, height: 100%)[#align(center + horizon)[#body]]
  block(
    width: 100%,
    height: 100%,
    fill: white,
    stroke: 3pt + palette.at("structure"),
    inset: (x: 0.45cm, y: 0.45cm),
    radius: 4pt,
  )[
    #if title == none {
      figure
    } else {
      grid(
        columns: (1fr,),
        rows: (auto, 1fr),
        text(size: 44pt, fill: palette.structure, weight: "bold")[#title],
        figure,
      )
    }
  ]
}

#let poster-portrait-figure-row(
  section,
  palette,
  default-side: left,
  name: "section",
  note-style: poster-portrait-note-style-defaults,
) = {
  if type(section) != dictionary {
    poster-portrait-takeaway-theme-error(name + " must be a dictionary")
  }
  let resolved-note-style = poster-portrait-resolve-style(
    section.at("note-style", default: (:)),
    note-style,
    name + ".note-style",
  )
  let side = section.at("figure-side", default: default-side)
  if side != left and side != right {
    poster-portrait-takeaway-theme-error("figure-side must be `left` or `right`")
  }
  let title = section.at("title", default: none)
  let figure = poster-portrait-required-section-content(section, "figure", name)
  let note = poster-portrait-required-section-content(section, "note", name)
  let figure-width = section.at("figure-width", default: 1.18fr)
  let note-width = section.at("note-width", default: 0.82fr)
  let figure-cell = poster-portrait-figure-box(figure, palette, title: title)
  let note-cell = poster-portrait-note-panel(note, palette, style: resolved-note-style)
  let ordered(figure, note) = if side == left { (figure, note) } else { (note, figure) }
  box(width: 100%, height: 100%)[
    #grid(
      columns: ordered(figure-width, note-width),
      gutter: poster-portrait-spacing,
      ..ordered(figure-cell, note-cell),
    )
  ]
}

#let poster-portrait-footer(resolved, palette, footer: auto, acknowledgements: auto, style: poster-portrait-footer-style-defaults) = {
  let footer-content = if footer == auto {
    resolved.venue
  } else {
    footer
  }
  let acknowledgements-content = if acknowledgements == auto {
    resolved.at("acknowledgements", default: [])
  } else {
    acknowledgements
  }
  let has-footer = footer-content != none and footer-content != []
  let has-acknowledgements = acknowledgements-content != none and acknowledgements-content != []
  if not has-footer and not has-acknowledgements {
    []
  } else {
    align(bottom)[
      #grid(
        columns: (1fr, 1fr),
        gutter: style.at("gutter"),
        align(left + bottom)[
          #if has-acknowledgements {
            text(size: style.at("text-size"), fill: palette.at("heading"))[#acknowledgements-content]
          }
        ],
        align(right + bottom)[
          #if has-footer {
            text(size: style.at("text-size"), fill: palette.at("heading"))[#footer-content]
          }
        ],
      )
    ]
  }
}

#let poster-portrait-figure-rows(sections, palette, note-style: poster-portrait-note-style-defaults) = {
  if sections == auto or sections == none {
    poster-portrait-takeaway-theme-error("sections is required")
  }
  if type(sections) != array {
    poster-portrait-takeaway-theme-error("sections must be an array")
  }
  if sections.len() < 2 {
    poster-portrait-takeaway-theme-error("sections must contain at least two items")
  }
  sections.enumerate().map(((index, section)) => poster-portrait-figure-row(
    section,
    palette,
    default-side: if calc.even(index) { left } else { right },
    name: "sections.at(" + str(index) + ")",
    note-style: note-style,
  ))
}

#let poster-portrait-resolve-figure-heights(figure-heights, section-count) = {
  if figure-heights == auto {
    (1fr,) * section-count
  } else if type(figure-heights) == array {
    if figure-heights.len() != section-count {
      poster-portrait-takeaway-theme-error("figure-heights length must match sections length")
    }
    figure-heights
  } else {
    poster-portrait-takeaway-theme-error("figure-heights must be auto or an array")
  }
}

#let poster-portrait-takeaway(
  headline-takeaway: auto,
  headline-detail: auto,
  headline-height: 12%,
  sections: auto,
  figure-heights: auto,
  conclusion-takeaway: auto,
  conclusion-detail: auto,
  conclusion-height: 15.6%,
  footer: auto,
  acknowledgements: auto,
  logo: auto,
  logo-relative-width: auto,
  config: none,
  theme: auto,
  palette: auto,
  title-style: (:),
  note-style: (:),
  footer-style: (:),
) = {
  context {
    let resolved = _current-poster-config(config)
    let resolved-palette = poster-portrait-resolve-palette(theme, palette)
    let resolved-title-style = poster-portrait-resolve-style(title-style, poster-portrait-title-style-defaults, "title-style")
    let resolved-note-style = poster-portrait-resolve-style(note-style, poster-portrait-note-style-defaults, "note-style")
    let resolved-footer-style = poster-portrait-resolve-style(footer-style, poster-portrait-footer-style-defaults, "footer-style")
    let resolved-headline-takeaway = poster-portrait-required-content(headline-takeaway, "headline-takeaway")
    let resolved-headline-detail = poster-portrait-required-content(headline-detail, "headline-detail")
    let resolved-conclusion-takeaway = poster-portrait-required-content(conclusion-takeaway, "conclusion-takeaway")
    let resolved-conclusion-detail = poster-portrait-required-content(conclusion-detail, "conclusion-detail")
    let figure-rows = poster-portrait-figure-rows(sections, resolved-palette, note-style: resolved-note-style)
    let resolved-figure-heights = poster-portrait-resolve-figure-heights(figure-heights, figure-rows.len())
    block(width: 100%, height: 100%)[
      #grid(
        columns: (1fr,),
        rows: (
          resolved-title-style.at("height"),
          headline-height,
        ) + resolved-figure-heights + (
          conclusion-height,
          resolved-footer-style.at("height"),
        ),
        gutter: 0.65cm,
        poster-portrait-compact-title(
          resolved,
          resolved-palette,
          logo: logo,
          logo-relative-width: logo-relative-width,
          style: resolved-title-style,
        ),
        poster-portrait-band(
          resolved-headline-takeaway,
          resolved-headline-detail,
          fill: resolved-palette.at("headline-fill"),
          takeaway-size: 56pt,
        ),
        ..figure-rows,
        poster-portrait-band(
          resolved-conclusion-takeaway,
          resolved-conclusion-detail,
          fill: resolved-palette.at("conclusion-fill"),
          takeaway-size: 50pt,
        ),
        poster-portrait-footer(resolved, resolved-palette, footer: footer, acknowledgements: acknowledgements, style: resolved-footer-style),
      )
    ]
  }
}
