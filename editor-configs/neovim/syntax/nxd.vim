" NXD syntax highlighting

if exists("b:current_syntax")
  finish
endif

" Language structure
syntax keyword nxdKeyword MODULE FUNC RETURN LET CONST SET

" Operators
syntax keyword nxdOperator ADD SUB MUL DIV EQ NEQ GT GTE LT LTE
syntax keyword nxdOperator AND OR NOT PIPE MOVE TO

" Types
syntax keyword nxdType int float string bool

" Literals
syntax match nxdNumber "\<\d\+\(\.\d\+\)\?\>"
syntax region nxdString start=+"+ skip=+\\"+ end=+"+

" Highlight groups
highlight default link nxdKeyword Keyword
highlight default link nxdOperator Operator
highlight default link nxdType Type
highlight default link nxdNumber Number
highlight default link nxdString String

let b:current_syntax = "nxd"
