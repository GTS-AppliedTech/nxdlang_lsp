module.exports = grammar({
  name: "nxd",

  externals: $ => [
    $._newline,
    $._indent,
    $._dedent,
    $._eof,
    ],

    extras: $ => [
    /[ \t]+/,
    ],

  rules: {
    source_file: $ => repeat(choice(
    $._declaration,
    $._newline
    )),

    _declaration: $ => choice(
      $.module_declaration,
      $.function_declaration,
      $.struct_declaration,
      $.enum_declaration,
      $.union_declaration,
      $.trait_declaration,
      $.impl_declaration,
      $.import_declaration,
    ),

    module_declaration: $ => seq(
      "MODULE",
      $.identifier,
    ),

    import_declaration: $ => seq(
    "IMPORT",
    field("path", $.import_path),
    optional(seq(
        "AS",
        field("alias", $.identifier)
    ))
    ),

    import_path: $ => seq(
    $.identifier,
    repeat(seq(".", $.identifier))
    ),

    function_declaration: $ => seq(
    optional("ASYNC"),
    "FUNC",
    $.identifier,
    "(",
    optional($.parameter_list),
    ")",
    choice(
    seq(":", field("return_type", $.type)),
    ":",
    blank()
    ),
    choice(
        seq(
        $._newline,
        $.block
        ),
        seq(
        optional($._newline),
        $._eof
        )
    )
    ),

    struct_declaration: $ => seq(
    "TYPE",
    field("name", $.identifier),
    "STRUCT",
    ":",
    $._newline,
    $._indent,
    repeat1(seq(
        $.struct_field,
        repeat($._newline)
    )),
    $._dedent
    ),

    struct_field: $ => seq(
    field("name", $.identifier),
    ":",
    field("type", $.type),
    optional(",")
    ),

    enum_declaration: $ => seq(
    "TYPE",
    field("name", $.identifier),
    "ENUM",
    ":",
    $._newline,
    $._indent,
    repeat1(seq(
        $.enum_variant,
        repeat($._newline)
    )),
    $._dedent
    ),

    enum_variant: $ => seq(
    $.identifier,
    optional(",")
    ),

    union_declaration: $ => seq(
    "TYPE",
    field("name", $.identifier),
    "UNION",
    ":",
    $._newline,
    $._indent,
    repeat1(seq(
        $.union_variant,
        repeat($._newline)
    )),
    $._dedent
    ),

    union_variant: $ => seq(
    field("name", $.identifier),
    "{",
    repeat($._newline),
    repeat(seq(
        $.struct_field,
        repeat($._newline)
    )),
    "}"
    ),

    trait_declaration: $ => seq(
    choice(
        seq("TYPE", field("name", $.identifier), "TRAIT"),
        seq("TRAIT", field("name", $.identifier))
    ),
    ":",
    $._newline,
    $._indent,
    repeat1(seq(
        $.trait_method,
        repeat($._newline)
    )),
    $._dedent
    ),

    trait_method: $ => seq(
    "FUNC",
    field("name", $.identifier),
    "(",
    optional(seq(
        $.identifier,
        repeat(seq(",", $.identifier))
    )),
    ")",
    optional(seq(":", $.type))
    ),

    impl_declaration: $ => seq(
    "IMPL",
    field("trait", $.identifier),
    "FOR",
    field("target", $.identifier),
    ":",
    $._newline,
    $._indent,
    repeat1(seq(
        $.impl_method,
        repeat($._newline)
    )),
    $._dedent
    ),

    impl_method: $ => seq(
    "FUNC",
    field("name", $.identifier),
    "(",
    optional(seq(
        $.identifier,
        repeat(seq(",", $.identifier))
    )),
    ")",
    optional(seq(":", $.type)),
    $._newline,
    field("body", $.block)
    ),

    block: $ => seq(
    $._indent,
    repeat($._newline),
    $.statement,
    repeat(seq(
        repeat1($._newline),
        $.statement
    )),
    repeat($._newline),
    $._dedent
    ),

    parameter_list: $ => seq(
      $.parameter,
      repeat(seq(",", $.parameter)),
    ),

    parameter: $ => seq(
      $.identifier,
      optional(seq(":", $.type)),
    ),

    type: $ => choice(
      "int",
      "float",
      "string",
      "bool",
      $.identifier,
    ),

    statement: $ => choice(
      $.let_statement,
      $.const_statement,
      $.return_statement,
      $.if_statement,
      $.loop_statement,
      $.match_statement,
      $.try_statement,
      $.spawn_statement,
      $.send_statement,
      $.recv_statement,
      $.await_statement,
      $.clone_statement,
      $.move_statement,
      $._expression,
    ),

    let_statement: $ => seq(
      "LET",
      $.identifier,
      "SET",
      $._expression,
    ),

    const_statement: $ => seq(
      "CONST",
      $.identifier,
      "SET",
      $._expression,
    ),

    return_statement: $ => seq(
    "RETURN",
    $._expression,
    ),

    clone_statement: $ => seq(
    "CLONE",
    field("source", $.identifier),
    "TO",
    field("target", $.identifier)
    ),

    move_statement: $ => seq(
    "MOVE",
    field("source", choice(
        $.identifier,
        $.number,
        $.string,
        $.boolean,
        $.none,
        $.call_expression,
        $.list_literal,
        $.map_literal,
        $.object_initializer
    )),
    "TO",
    field("target", choice(
        $.identifier,
        $.number,
        $.string,
        $.boolean,
        $.none,
        $.call_expression,
        $.list_literal,
        $.map_literal,
        $.object_initializer
    ))
    ),

    if_statement: $ => seq(
    "IF",
    field("condition", $._expression),
    optional(":"),
    $._newline,
    field("consequence", $.block),
    optional(seq(
        "ELSE",
        optional(":"),
        $._newline,
        field("alternative", $.block)
    ))
    ),

    loop_statement: $ => seq(
    "LOOP",
    optional(":"),
    $._newline,
    field("body", $.block)
    ),

    match_statement: $ => seq(
    "MATCH",
    field("value", $._expression),
    optional(":"),
    $._newline,
    repeat($._newline),
    repeat1($.case_clause),
    optional($.otherwise_clause)
    ),

    case_clause: $ => seq(
    "CASE",
    field("pattern", choice(
        $.number,
        $.string,
        $.identifier
    )),
    optional(":"),
    $._newline,
    field("body", $.block)
    ),

    otherwise_clause: $ => seq(
    "OTHERWISE",
    optional(":"),
    $._newline,
    field("body", $.block)
    ),

    try_statement: $ => seq(
    "TRY",
    ":",
    $._newline,
    field("body", $.block),
    optional($.catch_clause),
    optional($.finally_clause)
    ),

    catch_clause: $ => seq(
    "CATCH",
    ":",
    $._newline,
    field("body", $.block)
    ),

    finally_clause: $ => seq(
    "FINALLY",
    ":",
    $._newline,
    field("body", $.block)
    ),

    spawn_statement: $ => prec(1, seq(
    "SPAWN",
    field("call", $.call_expression)
    )),

    send_statement: $ => seq(
    "SEND",
    field("message", $._expression),
    "TO",
    field("target", $._expression)
    ),

    recv_statement: $ => prec(1, seq(
    "RECV",
    field("source", $.identifier)
    )),

    await_statement: $ => prec(4, seq(
    "AWAIT",
    field("target", $._expression)
    )),

    await_expression: $ => prec.right(3, seq(
    "AWAIT",
    field("target", $._expression)
    )),

    ping_expression: $ => prec.right(3, seq(
    "PING",
    field("target", $._expression)
    )),

    esc_expression: $ => prec.right(3, seq(
    "ESC",
    field("target", $._expression)
    )),

    timeout_expression: $ => prec.right(3, seq(
    "TIMEOUT",
    field("target", $._expression),
    field("duration", $._expression)
    )),

    task_expression: $ => seq(
    "TASK",
    "(",
    optional(seq(
        $._expression,
        repeat(seq(",", $._expression))
    )),
    ")"
    ),

    sync_expression: $ => seq(
    "SYNC",
    "(",
    optional(seq(
        $._expression,
        repeat(seq(",", $._expression))
    )),
    ")"
    ),

    channel_expression: $ => seq(
    "CHANNEL",
    "(",
    optional(seq(
        $.type,
        repeat(seq(",", $.type))
    )),
    ")"
    ),

    recv_expression: $ => prec.right(3, seq(
    "RECV",
    field("source", $._expression)
    )),

    spawn_expression: $ => prec.right(3, seq(
    "SPAWN",
    field("target", $._expression)
    )),

    _expression: $ => choice(
      $.identifier,
      $.number,
      $.string,
      $.boolean,
      $.none,
      $.binary_expression,
      $.unary_expression,
      $.comparison_expression,
      $.logical_expression,
      $.pipeline_expression,
      $.list_literal,
      $.map_literal,
      $.call_expression,
      $.member_expression,
      $.object_initializer,
      $.spawn_expression,
      $.recv_expression,
      $.await_expression,
      $.ping_expression,
      $.esc_expression,
      $.timeout_expression,
      $.task_expression,
      $.sync_expression,
      $.channel_expression,
      $.lambda_expression,
      $.parenthesized_expression,
    ),

    list_literal: $ => seq(
    "[",
    optional(seq(
        $._expression,
        repeat(seq(",", $._expression)),
        optional(",")
    )),
    "]"
    ),

    map_literal: $ => seq(
    "{",
    repeat($._newline),
    optional(seq(
        $.map_entry,
        repeat(seq(
        choice(
            seq(",", repeat($._newline)),
            repeat1($._newline)
        ),
        $.map_entry
        )),
        optional(","),
        repeat($._newline)
    )),
    "}"
    ),

    object_initializer: $ => prec(4, seq(
    field("type", $.identifier),
    field("fields", $.map_literal)
    )),

    map_entry: $ => seq(
    field("key", choice(
        $.identifier,
        $.lowercase_name,
        $.string
    )),
    ":",
    field("value", $._expression)
    ),

    lowercase_name: $ => /[a-z_][a-z0-9_]*/,

    call_expression: $ => prec(5, seq(
    field("function", $.identifier),
    "(",
    optional(seq(
        $._expression,
        repeat(seq(",", $._expression))
    )),
    ")"
    )),

    lambda_expression: $ => prec.right(-3, seq(
    "fn",
    "(",
    optional(seq(
        $.identifier,
        repeat(seq(",", $.identifier))
    )),
    ")",
    "=>",
    field("body", $._expression)
    )),

    parenthesized_expression: $ => seq(
    "(",
    $._expression,
    ")"
    ),

    member_expression: $ => prec.left(4, seq(
    field("object", $._expression),
    ".",
    field("member", $.identifier)
    )),

    binary_expression: $ => choice(
    prec.left(2, seq(
        field("left", $._expression),
        field("operator", choice("MUL", "DIV", "MOD")),
        field("right", $._expression)
    )),
    prec.left(1, seq(
        field("left", $._expression),
        field("operator", choice("ADD", "SUB")),
        field("right", $._expression)
    ))
    ),

    unary_expression: $ => prec(3, seq(
    field("operator", choice("SUB", "BORROW", "NOT")),
    field("operand", choice(
        $.identifier,
        $.number,
        $.string,
        $.boolean,
        $.none
    ))
    )),

    comparison_expression: $ => choice(
    prec.left(0, seq(
        field("left", $._expression),
        field("operator", choice(
        "EQ", "NEQ", "GT", "LT", "GTE", "LTE"
        )),
        field("right", $._expression)
    )),
    prec.left(0, seq(
        field("left", $._expression),
        field("operator", choice("AS", "IS")),
        field("right", choice(
        "int",
        "float",
        "string",
        "bool"
        ))
    ))
    ),

    logical_expression: $ => prec.left(-1, seq(
    field("left", $._expression),
    field("operator", choice("AND", "OR")),
    field("right", $._expression)
    )),

    pipeline_expression: $ => prec.left(-2, seq(
    field("value", $._expression),
    "PIPE",
    field("function", $.identifier)
    )),

    number: $ => /\d+(\.\d+)?/,

    string: $ => /"([^"\\]|\\.)*"/,

    boolean: $ => choice(
      "true",
      "false",
    ),

    none: $ => "none",

    identifier: $ => /[A-Z][A-Z0-9_]*/,
  },
});