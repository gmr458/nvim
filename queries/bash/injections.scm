; extends

((heredoc_redirect
   (heredoc_body) @injection.content
   (heredoc_end) @_lang)
 (#match? @_lang "\\c\\v^(EOF|EOS|EOT|END|SH|BASH)$")
 (#set! injection.language "bash"))
