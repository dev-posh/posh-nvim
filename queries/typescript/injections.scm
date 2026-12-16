; extends

(
  (template_string) @injection.content
  (#match? @injection.content "<fetch")
  (#set! injection.language "xml")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1)
)
