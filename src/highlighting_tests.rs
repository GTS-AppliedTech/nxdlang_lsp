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
