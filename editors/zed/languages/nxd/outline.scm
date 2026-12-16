; Function declarations
(function_declaration
  (identifier) @name) @item

; Struct declarations
(struct_declaration
  name: (identifier) @name) @item

; Enum declarations
(enum_declaration
  name: (identifier) @name) @item

; Union declarations
(union_declaration
  name: (identifier) @name) @item

; Trait declarations
(trait_declaration
  name: (identifier) @name) @item

; Implementation methods
(impl_method
  name: (identifier) @name) @item

; Trait methods
(trait_method
  name: (identifier) @name) @item