#import "@preview/js:0.1.3": *
#import "../core/config.typ": document-config

#let _js-document-layout(resolved, body) = {
  show: js.with(
    lang: resolved.at("lang"),
    seriffont: resolved.at("seriffont"),
    seriffont-cjk: resolved.at("seriffont-cjk"),
    sansfont: resolved.at("sansfont"),
    sansfont-cjk: resolved.at("sansfont-cjk"),
    paper: resolved.at("paper"),
    fontsize: resolved.at("fontsize"),
    baselineskip: auto,
    textwidth: auto,
    lines-per-page: auto,
    book: false,
    cols: 1,
  )
  set par(justify: resolved.at("justify"))
  body
}

#let _document-author-name-text(value) = {
  if type(value) == str {
    value
  } else if type(value) == content {
    if value.func() == linebreak or value.func() == [ ].func() {
      " "
    } else if value.has("text") {
      value.text
    } else if value.has("children") {
      value.children.fold("", (result, child) => result + _document-author-name-text(child))
    } else if value.has("body") {
      _document-author-name-text(value.body)
    } else if value.has("child") {
      _document-author-name-text(value.child)
    } else {
      ""
    }
  } else {
    ""
  }
}

#let document-title(config: none) = {
  let resolved = document-config(overrides: config)
  let authors = resolved.authors.map(a => (a.name, a.affiliation, a.email))
  // A single author's fields sit side by side. Multiple authors get one table each.
  let cells = if authors.len() == 1 { authors.first() } else { authors }
  // js.maketitle couples visible author content to the string-only PDF field.
  // Keep its title layout and boxtable while passing plain names to the PDF.
  set document(
    title: resolved.title,
    author: resolved.authors
      .map(author => _document-author-name-text(author.name))
      .filter(name => name != ""),
    keywords: (),
  )
  place(top + center, scope: "parent", float: true)[
    #set align(center)
    #v(2em)
    #text(1.7em, resolved.title)
    #v(1.5em)
    #pad(x: 2em, cells.map(boxtable).join("      ", default: ""))
    #v(1em)
    #resolved.date
    #v(1.5em)
    #if resolved.abstract != [] {
      block(width: 90%)[
        #set text(0.9em)
        _概要_
        #align(left)[#resolved.abstract]
      ]
      v(1.5em)
    }
  ]
}
