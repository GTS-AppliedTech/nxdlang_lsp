use nxd_language::frontend::highlighting::{SemanticTokenKind, collect_semantic_tokens};
use tower_lsp_server::ls_types::{
    SemanticToken, SemanticTokenModifier, SemanticTokenType, SemanticTokens, SemanticTokensLegend,
};

pub fn semantic_tokens_legend() -> SemanticTokensLegend {
    SemanticTokensLegend {
        token_types: vec![
            SemanticTokenType::VARIABLE,
            SemanticTokenType::PARAMETER,
            SemanticTokenType::FUNCTION,
            SemanticTokenType::TYPE,
            SemanticTokenType::NAMESPACE,
        ],
        token_modifiers: vec![SemanticTokenModifier::READONLY],
    }
}

pub(crate) fn utf16_column(line: &str, scalar_column: u32) -> u32 {
    line.chars()
        .take(scalar_column.saturating_sub(1) as usize)
        .map(|ch| ch.len_utf16() as u32)
        .sum()
}

pub(crate) fn scalar_column(line: &str, utf16_column: u32) -> u32 {
    let mut utf16_offset = 0;
    let mut scalar_offset = 0;

    for ch in line.chars() {
        let next_offset = utf16_offset + ch.len_utf16() as u32;

        if next_offset > utf16_column {
            break;
        }

        utf16_offset = next_offset;
        scalar_offset += 1;
    }

    scalar_offset + 1
}

pub fn nxd_semantic_tokens(source: &str) -> SemanticTokens {
    let mut tokens = collect_semantic_tokens(source);

    let lines: Vec<&str> = source.lines().collect();

    tokens.sort_by_key(|token| (token.span.line, token.span.column));

    let mut data = Vec::new();

    let mut previous_line = 0;
    let mut previous_column = 0;

    for token in tokens {
        let line = token.span.line.saturating_sub(1);

        let Some(line_text) = lines.get(line as usize) else {
            continue;
        };

        let column = utf16_column(line_text, token.span.column);

        let end_column = utf16_column(line_text, token.span.end_column);

        let length = end_column.saturating_sub(column);

        if length == 0 {
            continue;
        }

        let (token_type, modifiers) = match token.kind {
            SemanticTokenKind::Variable => (0, 0),
            SemanticTokenKind::Constant => (0, 1),
            SemanticTokenKind::Parameter => (1, 0),
            SemanticTokenKind::Function => (2, 0),
            SemanticTokenKind::Type => (3, 0),
            SemanticTokenKind::Module => (4, 0),
        };

        let delta_line = line - previous_line;

        let delta_start = if delta_line == 0 {
            column - previous_column
        } else {
            column
        };

        data.push(SemanticToken {
            delta_line,
            delta_start,
            length,
            token_type,
            token_modifiers_bitset: modifiers,
        });

        previous_line = line;
        previous_column = column;
    }

    SemanticTokens {
        result_id: None,
        data,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn converts_unicode_scalar_columns_to_utf16() {
        let line = "ABC😀VALUE";

        assert_eq!(utf16_column(line, 1), 0);
        assert_eq!(utf16_column(line, 4), 3);
        assert_eq!(utf16_column(line, 5), 5);
        assert_eq!(utf16_column(line, 10), 10);
    }

    #[test]
    fn encodes_semantic_tokens_after_unicode() {
        let source = concat!(
            "MODULE TEST\n",
            "FUNC MAIN():\n",
            "    LET VALUE SET 100\n",
            "    LET MESSAGE SET \"😀\" ADD VALUE\n",
        );

        let tokens = nxd_semantic_tokens(source);

        assert!(!tokens.data.is_empty());

        let mut line = 0;
        let mut column = 0;
        let mut found = false;

        for token in &tokens.data {
            line += token.delta_line;

            if token.delta_line == 0 {
                column += token.delta_start;
            } else {
                column = token.delta_start;
            }

            if line == 3 && token.token_type == 0 && column == 29 {
                found = true;
                break;
            }
        }

        assert!(found, "Expected VALUE at UTF-16 column 29");
    }

    #[test]
    fn encodes_semantic_tokens_with_crlf() {
        let source = concat!(
            "MODULE TEST\r\n",
            "FUNC MAIN():\r\n",
            "    LET VALUE SET 100\r\n",
        );

        let tokens = nxd_semantic_tokens(source);

        assert!(tokens.data.iter().any(|token| {
            token.token_type == 0 && token.delta_line == 1 && token.delta_start == 8
        }));
    }

    #[test]
    fn converts_utf16_columns_to_unicode_scalars() {
        let line = "ABC😀VALUE";

        assert_eq!(scalar_column(line, 0), 1);
        assert_eq!(scalar_column(line, 3), 4);
        assert_eq!(scalar_column(line, 5), 5);
        assert_eq!(scalar_column(line, 10), 10);
    }
}
