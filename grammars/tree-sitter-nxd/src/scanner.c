#include "tree_sitter/parser.h"

#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

enum TokenType {
    NEWLINE,
    INDENT,
    DEDENT,
    EOF_TOKEN
};

#define MAX_INDENT_DEPTH 256

typedef struct {
    uint32_t indent_stack[MAX_INDENT_DEPTH];
    uint32_t depth;
} Scanner;

void *tree_sitter_nxd_external_scanner_create(void) {
    Scanner *scanner = calloc(1, sizeof(Scanner));

    if (scanner != NULL) {
        scanner->indent_stack[0] = 0;
        scanner->depth = 1;
    }

    return scanner;
}

void tree_sitter_nxd_external_scanner_destroy(void *payload) {
    free(payload);
}

unsigned tree_sitter_nxd_external_scanner_serialize(
    void *payload,
    char *buffer
) {
    Scanner *scanner = payload;

    if (scanner == NULL || scanner->depth == 0 ||
        scanner->depth > MAX_INDENT_DEPTH) {
        return 0;
    }

    unsigned size = scanner->depth * sizeof(uint32_t);

    if (size > TREE_SITTER_SERIALIZATION_BUFFER_SIZE) {
        return 0;
    }

    memcpy(buffer, scanner->indent_stack, size);

    return size;
}

void tree_sitter_nxd_external_scanner_deserialize(
    void *payload,
    const char *buffer,
    unsigned length
) {
    Scanner *scanner = payload;

    if (scanner == NULL) {
        return;
    }

    scanner->depth = 1;
    scanner->indent_stack[0] = 0;

    if (length == 0 ||
        length % sizeof(uint32_t) != 0 ||
        length > sizeof(scanner->indent_stack)) {
        return;
    }

    memcpy(scanner->indent_stack, buffer, length);
    scanner->depth = length / sizeof(uint32_t);
}

static uint32_t measure_indentation(TSLexer *lexer) {
    uint32_t column = 0;

    while (lexer->lookahead == ' ' ||
           lexer->lookahead == '\t') {

        if (lexer->lookahead == '\t') {
            column += 1;
        } else {
            column++;
        }

        lexer->advance(lexer, true);
    }

    return column;
}

bool tree_sitter_nxd_external_scanner_scan(
    void *payload,
    TSLexer *lexer,
    const bool *valid_symbols
) {
    Scanner *scanner = payload;

    if (scanner == NULL || scanner->depth == 0) {
        return false;
    }

    if (valid_symbols[EOF_TOKEN] &&
        lexer->eof(lexer) &&
        scanner->depth == 1) {

        lexer->mark_end(lexer);
        lexer->result_symbol = EOF_TOKEN;
        return true;
    }

        if (valid_symbols[NEWLINE]) {
        if (lexer->lookahead == '\r') {
            lexer->advance(lexer, false);

            if (lexer->lookahead == '\n') {
                lexer->advance(lexer, false);
            }

            lexer->mark_end(lexer);
            lexer->result_symbol = NEWLINE;
            return true;
        }
            if (lexer->lookahead == '\n') {
        lexer->advance(lexer, false);
        lexer->mark_end(lexer);
        lexer->result_symbol = NEWLINE;
        return true;
    }
    }

    // Only measure indentation at the beginning of a line.
    if (!lexer->eof(lexer) && lexer->get_column(lexer) != 0) {
        return false;
    }
    
    uint32_t current_indent =
        scanner->indent_stack[scanner->depth - 1];

    if (valid_symbols[INDENT]) {
        uint32_t next_indent = measure_indentation(lexer);

        if (next_indent > current_indent &&
            scanner->depth < MAX_INDENT_DEPTH &&
            lexer->lookahead != '\n' &&
            lexer->lookahead != '\r' &&
            !lexer->eof(lexer)) {

            scanner->indent_stack[scanner->depth++] = next_indent;

            lexer->mark_end(lexer);
            lexer->result_symbol = INDENT;

            return true;
        }
    }

    if (valid_symbols[DEDENT] && scanner->depth > 1) {
        uint32_t next_indent;

        if (lexer->eof(lexer)) {
            next_indent = 0;
        } else {
            next_indent = measure_indentation(lexer);

            // Do not dedent on blank lines.
            if (lexer->lookahead == '\n' ||
                lexer->lookahead == '\r') {
                return false;
            }
        }

        if (next_indent < current_indent) {
            scanner->depth--;

            lexer->mark_end(lexer);
            lexer->result_symbol = DEDENT;

            return true;
        }
    }

    return false;
}