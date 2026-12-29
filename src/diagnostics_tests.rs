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
