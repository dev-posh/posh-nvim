; extends

; C# verbatim strings: @"<fetch>...</fetch>"
(
  (verbatim_string_literal) @injection.content
  (#match? @injection.content "<fetch[\\s>]")
  (#set! injection.language "xml")
  (#offset! @injection.content 0 2 0 -1)
)

; C# regular strings: "<fetch>...</fetch>"
(
  (string_literal) @injection.content
  (#match? @injection.content "<fetch[\\s>]")
  (#set! injection.language "xml")
  (#offset! @injection.content 0 1 0 -1)
)
