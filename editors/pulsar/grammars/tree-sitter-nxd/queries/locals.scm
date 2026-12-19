; Function scope
(function_declaration) @local.scope

; Lambda scope
(lambda_expression) @local.scope

; Variable definitions
(let_statement
  . (identifier) @local.definition)

; Constant definitions
(const_statement
  . (identifier) @local.definition)

; Function parameter definitions
(parameter
  (identifier) @local.definition)

; Variable references
; References in RETURN statements
(return_statement
  (identifier) @local.reference)
