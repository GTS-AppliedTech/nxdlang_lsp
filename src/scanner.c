#include "tree_sitter/parser.h"

#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

enum TokenType {
    NEWLINE,
    INDENT,
    DEDENT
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
    (void)payload;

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

    return false;
}