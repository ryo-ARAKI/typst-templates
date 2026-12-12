#import "../core/journal-abbrev.typ": abbreviate-journal

#let _cite-error(message) = panic("poster-cite: " + message)

#let _read-field(buffer) = {
  let field = buffer.match(regex("(?s)^\\s*([A-Za-z]+)\\s*=\\s*(.*?)\\s*$"))
  if field == none { return none }
  let (name, value) = field.captures
  if (
    (value.starts-with("{") and value.ends-with("}")) or
    (value.starts-with("\"") and value.ends-with("\""))
  ) {
    value = value.slice(1, -1).trim()
  }
  (lower(name), value.replace(regex("\\s+"), " "))
}

// Scan literal BibTeX entries. A comma ends a field only at the entry's
// outer level. Keep escaped pairs and runs of ordinary text together.
#let poster-citation-entry(key, source) = {
  let bib = read(source)
  let tokens = regex("(?s)\\\\[^\r\n]|[^@{},%\"\\\\\r\n]+|.")
  let depth = 0
  let quoted = false
  let comment = false
  let kind = none
  let entry-key = none
  let buffer = ""
  let fields = (author: none, title: none, journal: none, volume: none, year: none)

  for part in bib.matches(tokens) {
    let token = part.text
    if comment {
      if token == "\n" or token == "\r" { comment = false }
      continue
    }
    if token == "%" and depth <= 1 and not quoted {
      comment = true
      buffer += " "
      continue
    }
    if depth == 0 {
      if token == "@" {
        let header = bib.slice(part.start).match(regex("^@([A-Za-z]+)\\s*\\{"))
        if header != none { kind = header.captures.first() }
      } else if token == "{" and kind != none {
        depth = 1
        entry-key = none
        buffer = ""
      }
      continue
    }

    if depth == 1 and not quoted and token in (",", "}") {
      if entry-key == none {
        entry-key = buffer.trim()
      } else if entry-key == key {
        let field = _read-field(buffer)
        if field != none and field.first() in fields {
          fields.insert(..field)
        }
      }
      buffer = ""
      if token == "}" {
        if entry-key == key { return (kind: kind) + fields }
        kind = none
        depth = 0
      }
      continue
    }

    if token == "\"" and depth == 1 {
      quoted = not quoted
    } else if token == "{" {
      depth += 1
    } else if token == "}" and depth > 1 {
      depth -= 1
    }
    if entry-key == none or entry-key == key { buffer += token }
  }
  none
}

#let _display-journal(name) = {
  let arxiv = name.match(regex("(?i)^(?:arxiv\\s+preprint\\s+)?arxiv:([^\\s]+)$"))
  if arxiv == none { abbreviate-journal(name) } else { "arXiv:" + arxiv.captures.first() }
}

#let _surname(author) = {
  if "," in author { author.split(",").first().trim() } else { author.split(" ").last() }
}

#let _author-label(authors) = {
  if authors.len() <= 2 {
    authors.map(_surname).join(" and ")
  } else {
    _surname(authors.first()) + " et al."
  }
}

#let poster-short-citation(key, config, reference: none) = {
  let source = config.bibliography
  if source == none {
    _cite-error("metadata.bibliography is not set")
  }
  let entry = poster-citation-entry(key, source)
  if entry == none {
    // Unmatched @labels belong to Typst. An explicit poster-cite requires a key.
    if reference != none { return reference }
    _cite-error("entry not found for key `" + key + "` in " + repr(source))
  }

  let authors = if entry.author == none { () } else {
    entry.author.split(" and ").map(part => part.trim()).filter(part => part != "")
  }
  let missing(field) = _cite-error("entry `" + key + "` is missing " + field)
  if authors.len() == 0 { missing("author") }
  if entry.year in (none, "") { missing("year") }
  let author = _author-label(authors)
  let kind = lower(entry.kind)
  let fonts = ("Noto Sans", config.text-font).flatten()
  let italic(body) = text(font: fonts, style: "italic")[#body]
  if kind == "article" {
    if entry.journal in (none, "") { missing("journal") }
    let journal = italic(_display-journal(entry.journal))
    if entry.volume in (none, "") {
      [#author, #journal (#entry.year)]
    } else {
      [#author, #journal, #strong[#entry.volume] (#entry.year)]
    }
  } else {
    let title = if entry.title == none { "" } else {
      entry.title.replace("{", "").replace("}", "").trim()
    }
    if title == "" { missing("title") }
    [#author, #if kind == "book" { italic(title) } else { title } (#entry.year)]
  }
}
