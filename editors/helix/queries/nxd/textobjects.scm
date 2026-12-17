; Functions
(function_declaration) @function.around

(function_declaration
  (block) @function.inside)

; Classes and type declarations
(struct_declaration) @class.outer
(enum_declaration) @class.outer
(union_declaration) @class.outer
(trait_declaration) @class.outer
(impl_declaration) @class.outer

; Blocks
(block) @block.outer

; Conditional statements
(if_statement) @conditional.outer

(if_statement
  consequence: (block) @conditional.inner)

; Loops
(loop_statement) @loop.outer

(loop_statement
  body: (block) @loop.inner)
