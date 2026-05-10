#include <tree_sitter/parser.h>
#include <stdio.h>
#include <stdlib.h>

static bool token(TSLexer *lexer, bool (*type_char)(int32_t));
static void single_line_comment(TSLexer *lexer);
static bool bracketed_comment(TSLexer *lexer);
static bool non_quote_char(TSLexer *lexer);
static bool escape_char(TSLexer *lexer, bool (*type_char)(int32_t));
static bool quoted_token(TSLexer *lexer);
static bool double_quoted_list_token(TSLexer *lexer);
static bool back_quoted_string_token(TSLexer *lexer);
static bool number_token(TSLexer *lexer);
static bool comment_open(int32_t c0, int32_t c1);
static bool comment_close(int32_t c0, int32_t c1);
static bool comment_text(int32_t c);
static bool comment_1_char(int32_t c);
static bool comment_2_char(int32_t c);
static bool graphic_token_char(int32_t c);
static bool symbolic_control_char(int32_t c);
static bool symbolic_hexadecimal_char(int32_t c);
static bool variable_indicator_char(int32_t c);
static bool binary_constant_indicator(int32_t c0, int32_t c1);
static bool octal_constant_indicator(int32_t c0, int32_t c1);
static bool hexadecimal_constant_indicator(int32_t c0, int32_t c1);
static bool sign_char(int32_t c);
static bool positive_sign_char(int32_t c);
static bool negative_sign_char(int32_t c);
static bool decimal_point_char(int32_t c);
static bool exponent_char(int32_t c);
static bool end_char(int32_t c);
static bool _char(int32_t c);
static bool graphic_char(int32_t c);
static bool alphanumeric_char(int32_t c);
static bool alpha_char(int32_t c);
static bool letter_char(int32_t c);
static bool small_letter_char(int32_t c);
static bool capital_letter_char(int32_t c);
static bool decimal_digit_char(int32_t c);
static bool binary_digit_char(int32_t c);
static bool octal_digit_char(int32_t c);
static bool hexadecimal_digit_char(int32_t c);
static bool underscore_char(int32_t c);
static bool solo_char(int32_t c);
static bool cut_char(int32_t c);
static bool open_char(int32_t c);
static bool close_char(int32_t c);
static bool comma_char(int32_t c);
static bool semicolon_char(int32_t c);
static bool open_list_char(int32_t c);
static bool close_list_char(int32_t c);
static bool open_curly_char(int32_t c);
static bool close_curly_char(int32_t c);
static bool head_tail_separator_char(int32_t c);
static bool end_line_comment_char(int32_t c);
static bool layout_char(int32_t c);
static bool space_char(int32_t c);
static bool horizontal_tab_char(int32_t c);
static bool new_line_char(int32_t c);
static bool meta_char(int32_t c);
static bool backslash_char(int32_t c);
static bool single_quote_char(int32_t c);
static bool double_quote_char(int32_t c);
static bool back_quote_char(int32_t c);


// The ordering of this enum must match the order in the grammar’s externals array.
enum TokenType {
    // Comment
    SINGLE_LINE,
    BRACKETED,

    // Name
    LETTER_DIGIT,
    GRAPHIC,
    QUOTED,
    SEMICOLON,
    CUT,

    // Variable
    ANONYMOUS,
    NAMED,

    // Number
    FLOAT,
    INTEGER,

    // Double quoted list
    DOUBLE_QUOTED,

    // Back quoted string
    BACK_QUOTED,

    // Parentheses
    OPEN,
    CLOSE,

    // Brackets
    OPEN_LIST,
    CLOSE_LIST,

    // Braces
    OPEN_CURLY,
    CLOSE_CURLY,

    HT_SEP,
    COMMA,
    END
};

void * tree_sitter_prolog_external_scanner_create() {
    // ...
    return NULL;
}

void tree_sitter_prolog_external_scanner_destroy(void *payload) {
    // ...
}

unsigned tree_sitter_prolog_external_scanner_serialize(
    void *payload,
    char *buffer
) {
    // ...
    return 0;
}

void tree_sitter_prolog_external_scanner_deserialize(
    void *payload,
    const char *buffer,
    unsigned length
) {
    // ...
}

bool tree_sitter_prolog_external_scanner_scan(
    void *payload,
    TSLexer *lexer,
    const bool *valid_symbols
) {
    int32_t c0, c;
    while(!lexer->eof(lexer) && layout_char(lexer->lookahead)) {
        lexer->advance(lexer, true);
    }
    if(lexer->eof(lexer)) {
        return false;
    }
    c0 = lexer->lookahead;
    lexer->advance(lexer, false);
    c = lexer->lookahead;
    // Comment
    if(end_line_comment_char(c0)) {
        single_line_comment(lexer);
        lexer->mark_end(lexer);
        lexer->result_symbol = SINGLE_LINE;
        return true;
    }
    if(!lexer->eof(lexer) && comment_open(c0, c)) {
        lexer->advance(lexer, false);
        bracketed_comment(lexer);
        lexer->mark_end(lexer);
        lexer->result_symbol = BRACKETED;
        return true;
    }
    // End
    if(end_char(c0) && (layout_char(c) || end_line_comment_char(c))) {
        lexer->mark_end(lexer);
        lexer->result_symbol = END;
        return true;
    }
    if(end_char(c0) && lexer->eof(lexer)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = END;
        return true;
    }
    // Name
    if(small_letter_char(c0)) {
        token(lexer, alphanumeric_char);
        lexer->mark_end(lexer);
        lexer->result_symbol = LETTER_DIGIT;
        return true;
    }
    if(graphic_token_char(c0)) {
        token(lexer, graphic_token_char);
        lexer->mark_end(lexer);
        lexer->result_symbol = GRAPHIC;
        return true;
    }
    if(single_quote_char(c0)) {
        if(quoted_token(lexer)) {
            lexer->mark_end(lexer);
            lexer->result_symbol = QUOTED;
            return true;
        } else {
            return false;
        }
    }
    if(semicolon_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = SEMICOLON;
        return true;
    }
    if(cut_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = CUT;
        return true;
    }
    // Variable
    if(capital_letter_char(c0)) {
        token(lexer, alphanumeric_char);
        lexer->mark_end(lexer);
        lexer->result_symbol = NAMED;
        return true;
    }
    if(variable_indicator_char(c0)) {
        if(token(lexer, alphanumeric_char)) {
            lexer->result_symbol = NAMED;
        } else {
            lexer->result_symbol = ANONYMOUS;
        }
        lexer->mark_end(lexer);
        return true;
    }
    // Number
    if(!lexer->eof(lexer) && c0 == '0' && single_quote_char(c)) {
        lexer->mark_end(lexer);
        lexer->advance(lexer, false);
        while(true) {
            if(lexer->eof(lexer)) {
                break;
            }
            c = lexer->lookahead;
            if(single_quote_char(c)) {
                lexer->advance(lexer, false);
                if(single_quote_char(lexer->lookahead)) {
                    lexer->advance(lexer, false);
                    lexer->mark_end(lexer);
                    break;
                } else {
                    break;
                }
            }
            if(double_quote_char(c)) {
                lexer->advance(lexer, false);
                lexer->mark_end(lexer);
                break;
            }
            if(back_quote_char(c)) {
                lexer->advance(lexer, false);
                lexer->mark_end(lexer);
                break;
            }
            if(non_quote_char(lexer)) {
                lexer->mark_end(lexer);
                break;
            }
            break;
        }
        lexer->result_symbol = INTEGER;
        return true;
    }
    if(!lexer->eof(lexer) && binary_constant_indicator(c0, c)) {
        lexer->mark_end(lexer);
        lexer->advance(lexer, false);
        if(token(lexer, binary_digit_char)) {
            lexer->mark_end(lexer);
        }
        lexer->result_symbol = INTEGER;
        return true;
    }
    if(!lexer->eof(lexer) && octal_constant_indicator(c0, c)) {
        lexer->mark_end(lexer);
        lexer->advance(lexer, false);
        if(token(lexer, octal_digit_char)) {
            lexer->mark_end(lexer);
        }
        lexer->result_symbol = INTEGER;
        return true;
    }
    if(!lexer->eof(lexer) && hexadecimal_constant_indicator(c0, c)) {
        lexer->mark_end(lexer);
        lexer->advance(lexer, false);
        if(token(lexer, hexadecimal_digit_char)) {
            lexer->mark_end(lexer);
        }
        lexer->result_symbol = INTEGER;
        return true;
    }
    if(decimal_digit_char(c0)) {
        lexer->mark_end(lexer);
        if(number_token(lexer)) {
            lexer->result_symbol = FLOAT;
        } else {
            lexer->result_symbol = INTEGER;
        }
        return true;
    }
    // Quoted tokens.
    if(double_quote_char(c0)) {
        if(double_quoted_list_token(lexer)) {
            lexer->mark_end(lexer);
            lexer->result_symbol = DOUBLE_QUOTED;
            return true;
        } else {
            return false;
        }
    }
    if(back_quote_char(c0)) {
        if(back_quoted_string_token(lexer)) {
            lexer->mark_end(lexer);
            lexer->result_symbol = BACK_QUOTED;
            return true;
        } else {
            return false;
        }
    }
    // Other tokens.
    if(open_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = OPEN;
        return true;
    }
    if(close_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = CLOSE;
        return true;
    }
    if(open_list_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = OPEN_LIST;
        return true;
    }
    if(close_list_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = CLOSE_LIST;
        return true;
    }
    if(open_curly_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = OPEN_CURLY;
        return true;
    }
    if(close_curly_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = CLOSE_CURLY;
        return true;
    }
    if(head_tail_separator_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = HT_SEP;
        return true;
    }
    if(comma_char(c0)) {
        lexer->mark_end(lexer);
        lexer->result_symbol = COMMA;
        return true;
    }
    return false;
}

bool token(TSLexer *lexer, bool (*type_char)(int32_t)) {
    // int32_t count = 0;
    bool advanced = false;
    while(!lexer->eof(lexer) && (*type_char)(lexer->lookahead)) {
        lexer->advance(lexer, false);
        advanced = true;
        // count++;
    }
    return advanced;
}

void single_line_comment(TSLexer *lexer) {
    while(!lexer->eof(lexer) && !new_line_char(lexer->lookahead)) {
        lexer->advance(lexer, false);
    }
    lexer->advance(lexer, false);
}

bool bracketed_comment(TSLexer *lexer) {
    bool valid = false;
    int32_t c0, c;
    c0 = lexer->lookahead;
    lexer->advance(lexer, false);
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        lexer->advance(lexer, false);
        if(comment_close(c0, c)) {
            valid = true;
            break;
        }
        c0 = c;
    }
    return valid;
}

bool oct_escape_char(TSLexer *lexer) {
    int32_t c, code = 0;
    bool advanced = false;
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        if(backslash_char(c) || !octal_digit_char(c)) {
            break;
        }
        advanced = true;
        code *= 0o10;
        code += c - '0';
        if(code > 0x10ffff)
            return false;
        lexer->advance(lexer, false);
    }
    lexer->advance(lexer, false);
    return advanced && (code < 0xd800 || code > 0xdfff);
}

bool hex_escape_char(TSLexer *lexer) {
    int32_t c, code = 0;
    bool advanced = false;
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        if(backslash_char(c) || !hexadecimal_digit_char(c)) {
            break;
        }
        advanced = true;
        code *= 0x10;
        if('0' <= c && c <= '9')
            code += c - '0';
        else if('a' <= c && c <= 'f')
            code += c - 'a' + 0xa;
        else if('A' <= c && c <= 'F')
            code += c - 'A' + 0xa;
        if(code > 0x10ffff)
            return false;
        lexer->advance(lexer, false);
    }
    if(advanced) {
        lexer->advance(lexer, false);
        return code < 0xd800 || code > 0xdfff;
    } else {
        return false;
    }
    // lexer->advance(lexer, false);
    // return advanced && (code < 0xd800 || code > 0xdfff);
}

//*
bool non_quote_char(TSLexer *lexer) {
    int32_t c;
    c = lexer->lookahead;
    if(graphic_char(c) || alphanumeric_char(c) || solo_char(c) || space_char(c))
    {
        lexer->advance(lexer, false);
        return true;
    }
    if(backslash_char(c)) {
        lexer->advance(lexer, false);
        c = lexer->lookahead;
        if(meta_char(c) || symbolic_control_char(c)) {
            lexer->advance(lexer, false);
            return true;
        }
        if(octal_digit_char(c)) {
            return oct_escape_char(lexer);
            // if(escape_char(lexer, octal_digit_char)) {
            //     return true;
            // } else {
            //     return false;
            // }
        }
        if(symbolic_hexadecimal_char(c)) {
            lexer->advance(lexer, false);
            return hex_escape_char(lexer);
            // if(escape_char(lexer, hexadecimal_digit_char)) {
            //     return true;
            // } else {
            //     return false;
            // }
        }
        if(new_line_char(c)) {
            lexer->advance(lexer, false);
            return true;
        }
        return false;
    }
    return false;
}
// */

bool escape_char(TSLexer *lexer, bool (*type_char)(int32_t)) {
    // TODO: Validate UTF-8.
    if(token(lexer, type_char) && backslash_char(lexer->lookahead)) {
        lexer->advance(lexer, false);
        return true;
    } else {
        return false;
    }
}

bool quoted_token(TSLexer *lexer) {
    int32_t c;
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        /*
        if(graphic_char(c)
            || alphanumeric_char(c)
            || solo_char(c)
            || space_char(c)
        ) {
            lexer->advance(lexer, false);
            continue;
        }
        if(backslash_char(c)) {
            lexer->advance(lexer, false);
            c = lexer->lookahead;
            if(meta_char(c) || symbolic_control_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            if(octal_digit_char(c)) {
                lexer->advance(lexer, false);
                if(escape_char(lexer, octal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(symbolic_hexadecimal_char(c)) {
                lexer->advance(lexer, false);
                if(escape_char(lexer, hexadecimal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(new_line_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            return false;
        }
        // */
        if(single_quote_char(c)) {
            lexer->advance(lexer, false);
            if(single_quote_char(lexer->lookahead)) {
                lexer->advance(lexer, false);
                continue;
            } else {
                lexer->mark_end(lexer);
                break;
            }
        }
        if(double_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(back_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(non_quote_char(lexer)) {
            continue;
        }
        return false;
    }
    return true;
}

bool double_quoted_list_token(TSLexer *lexer) {
    int32_t c;
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        /*
        if(graphic_char(c)
            || alphanumeric_char(c)
            || solo_char(c)
            || space_char(c)
        ) {
            lexer->advance(lexer, false);
            continue;
        }
        if(backslash_char(c)) {
            lexer->advance(lexer, false);
            c = lexer->lookahead;
            if(meta_char(c) || symbolic_control_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            if(octal_digit_char(c)) {
                if(escape_char(lexer, octal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(symbolic_hexadecimal_char(c)) {
                lexer->advance(lexer, false);
                if(escape_char(lexer, hexadecimal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(new_line_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            return false;
        }
        // */
        if(single_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(double_quote_char(c)) {
            lexer->advance(lexer, false);
            if(double_quote_char(lexer->lookahead)) {
                lexer->advance(lexer, false);
                continue;
            } else {
                lexer->mark_end(lexer);
                break;
            }
        }
        if(back_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(non_quote_char(lexer)) {
            continue;
        }
        return false;
    }
    return true;
}

bool back_quoted_string_token(TSLexer *lexer) {
    int32_t c;
    while(!lexer->eof(lexer)) {
        c = lexer->lookahead;
        /*
        if(graphic_char(c)
            || alphanumeric_char(c)
            || solo_char(c)
            || space_char(c)
        ) {
            lexer->advance(lexer, false);
            continue;
        }
        if(backslash_char(c)) {
            lexer->advance(lexer, false);
            c = lexer->lookahead;
            if(meta_char(c) || symbolic_control_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            if(octal_digit_char(c)) {
                if(escape_char(lexer, octal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(symbolic_hexadecimal_char(c)) {
                lexer->advance(lexer, false);
                if(escape_char(lexer, hexadecimal_digit_char)) {
                    continue;
                } else {
                    return false;
                }
            }
            if(new_line_char(c)) {
                lexer->advance(lexer, false);
                continue;
            }
            return false;
        }
        // */
        if(single_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(double_quote_char(c)) {
            lexer->advance(lexer, false);
            continue;
        }
        if(back_quote_char(c)) {
            lexer->advance(lexer, false);
            if(back_quote_char(lexer->lookahead)) {
                lexer->advance(lexer, false);
                continue;
            } else {
                lexer->mark_end(lexer);
                break;
            }
        }
        if(non_quote_char(lexer)) {
            continue;
        }
        return false;
    }
    return true;
}

bool number_token(TSLexer *lexer) {
    bool is_float = false;
    while(true) {
        // Integer
        token(lexer, decimal_digit_char);
        lexer->mark_end(lexer);
        if(!decimal_point_char(lexer->lookahead)) {
            break;
        }
        lexer->advance(lexer, false);
        if(!token(lexer, decimal_digit_char)) {
            break;
        }
        // Float
        is_float = true;
        lexer->mark_end(lexer);
        if(exponent_char(lexer->lookahead)) {
            lexer->advance(lexer, false);
            if(sign_char(lexer->lookahead)) {
                lexer->advance(lexer, false);
            }
        }
        if(token(lexer, decimal_digit_char)) {
            lexer->mark_end(lexer);
        }
        break;
    }
    return is_float;
}




bool comment_open(int32_t c0, int32_t c1) {
    return comment_1_char(c0) && comment_2_char(c1);
}
bool comment_close(int32_t c0, int32_t c1) {
    return comment_2_char(c0) && comment_1_char(c1);
}

bool comment_text(int32_t c) {
    // return _char(c);
    return c >= 0;
}

bool comment_1_char(int32_t c) {
    return c == '/';
}
bool comment_2_char(int32_t c) {
    return c == '*';
}

bool graphic_token_char(int32_t c) {
    return graphic_char(c) || backslash_char(c);
}

bool symbolic_control_char(int32_t c) {
    return c == 'a'
        || c == 'b'
        || c == 'f'
        || c == 'r'
        || c == 't'
        || c == 'n'
        || c == 'v';
}

bool symbolic_hexadecimal_char(int32_t c) {
    return c == 'x';
}

bool variable_indicator_char(int32_t c) {
    return underscore_char(c);
}

bool binary_constant_indicator(int32_t c0, int32_t c1) {
    return c0 == '0' && c1 == 'b';
}
bool octal_constant_indicator(int32_t c0, int32_t c1) {
    return c0 == '0' && c1 == 'o';
}
bool hexadecimal_constant_indicator(int32_t c0, int32_t c1) {
    return c0 == '0' && c1 == 'x';
}

bool sign_char(int32_t c) {
    return positive_sign_char(c) || negative_sign_char(c);
}
bool positive_sign_char(int32_t c) {
    return c == '+';
}
bool negative_sign_char(int32_t c) {
    return c == '-';
}
bool decimal_point_char(int32_t c) {
    return c == '.';
}
bool exponent_char(int32_t c) {
    return c == 'e' || c == 'E';
}

bool end_char(int32_t c) {
    return c == '.';
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Processor character set.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool _char(int32_t c) {
    return graphic_char(c)
        || alphanumeric_char(c)
        || solo_char(c)
        || layout_char(c)
        || meta_char(c);
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Graphic characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool graphic_char(int32_t c) {
    return c == '#'
        || c == '$'
        || c == '&'
        || c == '*'
        || c == '+'
        || c == '-'
        || c == '.'
        || c == '/'
        || c == ':'
        || c == '<'
        || c == '='
        || c == '>'
        || c == '?'
        || c == '@'
        || c == '^'
        || c == '~';
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Alphanumeric characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool alphanumeric_char(int32_t c) {
    return alpha_char(c) || decimal_digit_char(c);
}

bool alpha_char(int32_t c) {
    return letter_char(c) || underscore_char(c);
}
bool letter_char(int32_t c) {
    return capital_letter_char(c) || small_letter_char(c);
}
bool small_letter_char(int32_t c) {
    return 'a' <= c && c <= 'z';
}
bool capital_letter_char(int32_t c) {
    return 'A' <= c && c <= 'Z';
}
bool decimal_digit_char(int32_t c) {
    return '0' <= c && c <= '9';
}
bool binary_digit_char(int32_t c) {
    return '0' == c || c == '1';
}
bool octal_digit_char(int32_t c) {
    return '0' <= c && c <= '7';
}
bool hexadecimal_digit_char(int32_t c) {
    return ('0' <= c && c <= '9')
        || ('a' <= c && c <= 'f')
        || ('A' <= c && c <= 'F');
}
bool underscore_char(int32_t c) {
    return c == '_';
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Solo characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool solo_char(int32_t c) {
    return cut_char(c)
        || open_char(c)
        || close_char(c)
        || comma_char(c)
        || semicolon_char(c)
        || open_list_char(c)
        || close_list_char(c)
        || open_curly_char(c)
        || close_curly_char(c)
        || head_tail_separator_char(c)
        || end_line_comment_char(c);
}

bool cut_char(int32_t c) {
    return c == '!';
}
bool open_char(int32_t c) {
    return c == '(';
}
bool close_char(int32_t c) {
    return c == ')';
}
bool comma_char(int32_t c) {
    return c == ',';
}
bool semicolon_char(int32_t c) {
    return c == ';';
}
bool open_list_char(int32_t c) {
    return c == '[';
}
bool close_list_char(int32_t c) {
    return c == ']';
}
bool open_curly_char(int32_t c) {
    return c == '{';
}
bool close_curly_char(int32_t c) {
    return c == '}';
}
bool head_tail_separator_char(int32_t c) {
    return c == '|';
}
bool end_line_comment_char(int32_t c) {
    return c == '%';
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Layout characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool layout_char(int32_t c) {
    return space_char(c) || horizontal_tab_char(c) || new_line_char(c);
}

bool space_char(int32_t c) {
    return c == ' ';
}
bool horizontal_tab_char(int32_t c) {
    return c == '\t';
}
bool new_line_char(int32_t c) {
    return c == '\n';
}

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta characters.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

bool meta_char(int32_t c) {
    return backslash_char(c)
        || single_quote_char(c)
        || double_quote_char(c)
        || back_quote_char(c);
}

bool backslash_char(int32_t c) {
    return c == '\\';
}
bool single_quote_char(int32_t c) {
    return c == '\'';
}
bool double_quote_char(int32_t c) {
    return c == '"';
}
bool back_quote_char(int32_t c) {
    return c == '`';
}
