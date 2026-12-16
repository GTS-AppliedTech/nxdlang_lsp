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
] @keyword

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
] @keyword

; Arithmetic operators
[
  "ADD"
  "SUB"
  "MUL"
  "DIV"
  "MOD"
] @operator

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
] @operator

; Logical operators
[
  "AND"
  "OR"
  "NOT"
] @operator

; Ownership operators
[
  "MOVE"
  "CLONE"
  "BORROW"
] @operator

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
"=>" @operator

; Pipeline operator
"PIPE" @operator


; Literals
(number) @number
(string) @string
(boolean) @boolean
(none) @constant.builtin

; Types
(type) @type

; Named type declarations
(struct_declaration
  name: (identifier) @type.definition)

(enum_declaration
  name: (identifier) @type.definition)

(union_declaration
  name: (identifier) @type.definition)

; Trait and implementation names
(trait_declaration
  name: (identifier) @type.definition)

(impl_declaration
  trait: (identifier) @type)

(impl_declaration
  target: (identifier) @type)

; Structure fields
(struct_field
  name: (identifier) @property)

; Object initializer fields
(map_entry
  key: (identifier) @property)

(map_entry
  key: (lowercase_name) @property)

; Trait method declarations
(trait_method
  name: (identifier) @function.method)

; Implementation method declarations
(impl_method
  name: (identifier) @function.method)

; Enum variants
(enum_variant
  (identifier) @constant)

; Union variant names
(union_variant
  name: (identifier) @constructor)

; Function declarations
(function_declaration
  (identifier) @function)

; Function calls
(call_expression
  function: (identifier) @function.call)

; Variable declarations
(let_statement
  . (identifier) @variable)

; Variable references in RETURN statements
(return_statement
  (identifier) @variable)

; Constant declarations
(const_statement
  . (identifier) @constant)

; Function parameters
(parameter
  (identifier) @variable.parameter)

; Lambda expressions
"fn" @keyword.function
