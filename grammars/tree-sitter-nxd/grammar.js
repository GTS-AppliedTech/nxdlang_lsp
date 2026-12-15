module.exports = grammar({
  name: "nxd",

  externals: $ => [
    $._newline,
    $._indent,
    $._dedent,
    ],

    extras: $ => [
    /[ \t]+/,
    ],

  rules: {
    source_file: $ => repeat($._declaration),

    _declaration: $ => choice(
      $.module_declaration,
      $.function_declaration,
    ),

    module_declaration: $ => seq(
      "MODULE",
      $.identifier,
    ),

    function_declaration: $ => seq(
    "FUNC",
    $.identifier,
    "(",
    optional($.parameter_list),
    ")",
    optional(":"),
    optional(seq(
        $._newline,
        $.block
    )),
    ),

    block: $ => seq(
    $._indent,
    repeat1(seq(
        $.statement,
        optional($._newline)
    )),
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
      optional($._expression),
    ),

    _expression: $ => choice(
      $.identifier,
      $.number,
      $.string,
      $.boolean,
      $.none,
    ),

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