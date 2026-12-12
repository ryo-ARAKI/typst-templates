#import "tokens.typ": document-defaults, slide-defaults, poster-defaults
#import "metadata.typ": normalize-metadata

#let _resolve-config(defaults, overrides: none) = {
  normalize-metadata(if overrides == none { defaults } else { defaults + overrides })
}

#let document-config = _resolve-config.with(document-defaults)
#let slide-config = _resolve-config.with(slide-defaults)
#let poster-config = _resolve-config.with(poster-defaults)
