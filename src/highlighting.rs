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

pub fn nxd_semantic_tokens(source: &str) -> SemanticTokens {
    let mut tokens = collect_semantic_tokens(source);

    tokens.sort_by_key(|token| (token.span.line, token.span.column));

    let mut data = Vec::new();

    let mut previous_line = 0;
    let mut previous_column = 0;

    for token in tokens {
        let line = token.span.line.saturating_sub(1);
        let column = token.span.column.saturating_sub(1);

        let length = token.span.end_column.saturating_sub(token.span.column);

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
