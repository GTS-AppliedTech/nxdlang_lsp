; Function definitions
(function_declaration
  (identifier) @name) @definition.function

; Type definitions
(struct_declaration
  name: (identifier) @name) @definition.class

(enum_declaration
  name: (identifier) @name) @definition.class

(union_declaration
  name: (identifier) @name) @definition.class

; Trait definitions
(trait_declaration
  name: (identifier) @name) @definition.interface

; Module definitions
(module_declaration
  (identifier) @name) @definition.module