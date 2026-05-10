/**
 * @file Prolog grammar for tree-sitter
 * @author notoria
 * @license MIT
 */

/// <reference types="tree-sitter-cli/dsl" />
// @ts-check

export default grammar({
  name: "prolog",

  // extras: $ => [],

  externals: $ => [
    // Comment
    $.single_line,
    $.bracketed,
    // Name
    $.letter_digit,
    $.graphic,
    $.quoted,
    $.semicolon,
    $.cut,
    // Variable
    $.anonymous,
    $.named,
    // Number
    $.float,
    $.integer,
    // Double quoted list
    $.double_quoted,
    // Back quoted string
    $.back_quoted,
    // Parentheses
    $.open,
    $.close,
    // Brackets
    $.open_list,
    $.close_list,
    // Braces
    $.open_curly,
    $.close_curly,

    $.ht_sep,
    $.comma,
    // End
    $.end
  ],

  // conflicts: $ => [],

  rules: {
    source_file: $ => repeat(choice(
      $.comment,
      $.name,
      $.variable,
      $.number,
      $.double_quoted,
      $.back_quoted,
      $.parentheses,
      $.brackets,
      $.braces,
      $.ht_sep,
      $.comma,
      $.end
    )),
    comment: $ => choice($.single_line, $.bracketed),
    name: $ => choice(
      $.letter_digit, $.graphic, $.quoted, $.semicolon, $.cut
    ),
    variable: $ => choice($.named, $.anonymous),
    number: $ => choice($.float, $.integer),
    // _tuple0: $ => seq($.open, repeat1($._token), $.close),
    parentheses: $ => choice($.open, $.close),
    brackets: $ => choice($.open_list, $.close_list),
    braces: $ => choice($.open_curly, $.close_curly)
  }
});
