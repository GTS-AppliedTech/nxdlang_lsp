use crate::highlighting::utf16_column;
use nxd_language::diagnostics::severity::DiagnosticSeverity as NxdSeverity;
use nxd_language::diagnostics::validation::LanguageDiagnostic;
use tower_lsp_server::ls_types::{Diagnostic, DiagnosticSeverity, NumberOrString, Position, Range};

pub fn language_diagnostic_to_lsp(diagnostic: &LanguageDiagnostic, source: &str) -> Diagnostic {
    let severity = match diagnostic.severity {
        NxdSeverity::Error => DiagnosticSeverity::ERROR,
        NxdSeverity::Warning => DiagnosticSeverity::WARNING,
    };

    let lines: Vec<&str> = source.lines().collect();

    let start_line = diagnostic.span.line.saturating_sub(1);
    let end_line = diagnostic.span.end_line.saturating_sub(1);

    let start_column = lines
        .get(start_line as usize)
        .map(|line| utf16_column(line, diagnostic.span.column))
        .unwrap_or(0);

    let end_column = lines
        .get(end_line as usize)
        .map(|line| utf16_column(line, diagnostic.span.end_column))
        .unwrap_or(0);

    Diagnostic {
        range: Range {
            start: Position {
                line: start_line,
                character: start_column,
            },
            end: Position {
                line: end_line,
                character: end_column,
            },
        },

        severity: Some(severity),

        code: Some(NumberOrString::String(diagnostic.code.clone())),

        source: Some("NXD".to_string()),

        message: diagnostic.message.clone(),

        ..Diagnostic::default()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use nxd_language::diagnostics::span::SourceSpan;

    #[test]
    fn converts_diagnostic_columns_to_utf16() {
        let source = "ABC😀VALUE";

        let diagnostic = LanguageDiagnostic {
            code: "NXD-TEST".to_string(),
            message: "Test diagnostic".to_string(),
            span: SourceSpan {
                line: 1,
                column: 5,
                end_line: 1,
                end_column: 10,
            },
            severity: NxdSeverity::Error,
        };

        let result = language_diagnostic_to_lsp(&diagnostic, source);

        assert_eq!(result.range.start.line, 0);
        assert_eq!(result.range.start.character, 5);
        assert_eq!(result.range.end.character, 10);
    }
}
