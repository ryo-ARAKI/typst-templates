#let normalize-metadata(config) = {
  let authors = config.at("authors", default: ())
  if type(authors) != array or not authors.all(entry => type(entry) == dictionary) {
    panic("metadata.authors must be an array of author dictionaries")
  }
  let empty = (name: [], affiliation: [], email: [])
  config + (authors: authors.map(entry => empty + entry),)
}
