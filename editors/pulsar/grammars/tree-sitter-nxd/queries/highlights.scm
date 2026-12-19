; NXD keywords
[
  "MODULE"
  "IMPORT"
  "TYPE"
  "STRUCT"
  "ENUM"
  "UNION"
  "TRAIT"
  "IMPL"
  "FUNC"
  "ASYNC"
  "LET"
  "CONST"
  "SET"
  "RETURN"
  "IF"
  "ELSE"
  "MATCH"
  "CASE"
  "OTHERWISE"
  "LOOP"
  "TRY"
  "CATCH"
  "FINALLY"
  "FOR"
  "TO"
] @keyword.control.nxd

; Concurrency keywords
[
  "SPAWN"
  "SEND"
  "RECV"
  "AWAIT"
  "PING"
  "ESC"
  "TIMEOUT"
  "TASK"
  "SYNC"
  "CHANNEL"
] @keyword.control.nxd

; Arithmetic operators
[
  "ADD"
  "SUB"
  "MUL"
  "DIV"
  "MOD"
] @keyword.operator.nxd

; Comparison operators
[
  "EQ"
  "NEQ"
  "GT"
  "LT"
  "GTE"
  "LTE"
  "AS"
  "IS"
] @keyword.operator.nxd

; Logical operators
[
  "AND"
  "OR"
  "NOT"
] @keyword.operator.nxd

; Ownership operators
[
  "MOVE"
  "CLONE"
  "BORROW"
] @keyword.operator.nxd

; Brackets and delimiters
[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
] @punctuation.bracket

; Separators
[
  ","
  ":"
  "."
] @punctuation.delimiter

; Lambda arrow
"=>" @keyword.operator.nxd

; Pipeline operator
"PIPE" @keyword.operator.nxd


; Literals
(number) @constant.numeric.nxd
(string) @string.quoted.double.nxd
(boolean) @constant.language.boolean.nxd
(none) @constant.language.nxd

; Types
(type) @storage.type.nxd

; Named type declarations
(struct_declaration
  name: (identifier) @entity.name.type.nxd)

(enum_declaration
  name: (identifier) @entity.name.type.nxd)

(union_declaration
  name: (identifier) @entity.name.type.nxd)

; Trait and implementation names
(trait_declaration
  name: (identifier) @entity.name.type.nxd)

(impl_declaration
  trait: (identifier) @entity.name.type.nxd)

(impl_declaration
  target: (identifier) @entity.name.type.nxd)

; Structure fields
(struct_field
  name: (identifier) @variable.other.property.nxd)

; Object initializer fields
(map_entry
  key: (identifier) @variable.other.property.nxd)

(map_entry
  key: (lowercase_name) @variable.other.property.nxd)

; Trait method declarations
(trait_method
  name: (identifier) @entity.name.function.method.nxd)

; Implementation method declarations
(impl_method
  name: (identifier) @entity.name.function.method.nxd)

; Enum variants
(enum_variant
  (identifier) @constant.other.nxd)

; Union variant names
(union_variant
  name: (identifier) @entity.name.type.nxd)

; Function declarations
(function_declaration
  (identifier) @entity.name.function.nxd)

; Function calls
(call_expression
  function: (identifier) @support.other.function.nxd)

; Variable declarations
(let_statement
  . (identifier) @variable.other.nxd)

; Variable references in RETURN statements
(return_statement
  (identifier) @variable.other.nxd)

; Constant declarations
(const_statement
  . (identifier) @constant.other.nxd)

; Function parameters
(parameter
  (identifier) @variable.parameter.nxd)

; Lambda expressions
"fn" @keyword.declaration.function.nxd
