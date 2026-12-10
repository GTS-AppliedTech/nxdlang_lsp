use crate::completion::{
    nxd_completion_items, nxd_function_completion_items, nxd_member_completion_items,
    nxd_object_initializer_completion_items, nxd_operator_completion_items,
    nxd_scope_completion_items,
};
use crate::diagnostics::language_diagnostic_to_lsp;
use crate::documents::DocumentStore;
use crate::highlighting::{nxd_semantic_tokens, scalar_column, semantic_tokens_legend};
use crate::hover::hover_info_to_lsp;

use nxd_language::diagnostics::validation::validate_source;
use nxd_language::frontend::completion::{
    expected_binary_type_at_position, expected_call_argument_type_at_position,
};
use nxd_language::frontend::hover::hover_at;

use tower_lsp_server::jsonrpc::Result;
use tower_lsp_server::ls_types::*;
use tower_lsp_server::{Client, LanguageServer};

#[derive(Debug)]
pub struct Backend {
    client: Client,
    documents: DocumentStore,
}

impl Backend {
    pub fn new(client: Client) -> Self {
        Self {
            client,
            documents: DocumentStore::new(),
        }
    }

    async fn publish_nxd_diagnostics(&self, uri: Uri, source: &str) {
        let validation = validate_source(source);

        let diagnostics = validation
            .diagnostics
            .iter()
            .map(|diagnostic| language_diagnostic_to_lsp(diagnostic, source))
            .collect();

        self.client
            .publish_diagnostics(uri, diagnostics, None)
            .await;
    }
}

impl LanguageServer for Backend {
    async fn initialize(&self, _: InitializeParams) -> Result<InitializeResult> {
        let mut result = InitializeResult::default();

        result.capabilities.text_document_sync =
            Some(TextDocumentSyncCapability::Kind(TextDocumentSyncKind::FULL));

        result.capabilities.completion_provider = Some(CompletionOptions {
            trigger_characters: Some(vec![
                ".".to_string(),
                "(".to_string(),
                ",".to_string(),
                " ".to_string(),
            ]),
            ..CompletionOptions::default()
        });

        result.capabilities.hover_provider = Some(HoverProviderCapability::Simple(true));

        result.capabilities.semantic_tokens_provider = Some(
            SemanticTokensServerCapabilities::SemanticTokensOptions(SemanticTokensOptions {
                legend: semantic_tokens_legend(),
                full: Some(SemanticTokensFullOptions::Bool(true)),
                range: None,
                ..SemanticTokensOptions::default()
            }),
        );

        Ok(result)
    }

    async fn initialized(&self, _: InitializedParams) {
        self.client
            .log_message(MessageType::INFO, "NXD language server initialized.")
            .await;
    }

    async fn shutdown(&self) -> Result<()> {
        Ok(())
    }

    async fn did_open(&self, params: DidOpenTextDocumentParams) {
        let document = params.text_document;
        let uri = document.uri;
        let source = document.text;

        self.documents.insert(uri.clone(), source.clone()).await;

        self.publish_nxd_diagnostics(uri, &source).await;
    }

    async fn did_change(&self, params: DidChangeTextDocumentParams) {
        let Some(change) = params.content_changes.into_iter().last() else {
            return;
        };

        let uri = params.text_document.uri;
        let source = change.text;

        self.documents.insert(uri.clone(), source.clone()).await;

        self.publish_nxd_diagnostics(uri, &source).await;
    }

    async fn did_close(&self, params: DidCloseTextDocumentParams) {
        let uri = params.text_document.uri;

        self.documents.remove(&uri).await;

        self.client.publish_diagnostics(uri, Vec::new(), None).await;
    }

    async fn completion(&self, params: CompletionParams) -> Result<Option<CompletionResponse>> {
        let text_document_position = params.text_document_position;

        let uri = text_document_position.text_document.uri;

        let position = text_document_position.position;

        let Some(source) = self.documents.get(&uri).await else {
            return Ok(None);
        };

        let line = position.line + 1;

        let Some(line_text) = source.lines().nth(position.line as usize) else {
            return Ok(None);
        };

        let column = scalar_column(line_text, position.character);

        let items: Vec<CompletionItem> = nxd_member_completion_items(&source, line, column)
            .or_else(|| nxd_object_initializer_completion_items(&source, line, column))
            .or_else(|| nxd_operator_completion_items(&source, line, column))
            .unwrap_or_else(|| {
                let expected_type = expected_call_argument_type_at_position(&source, line, column)
                    .or_else(|| expected_binary_type_at_position(&source, line, column));
                let mut items =
                    nxd_scope_completion_items(&source, line, column).unwrap_or_default();

                items.extend(
                    nxd_function_completion_items(&source, line, column).unwrap_or_default(),
                );

                if expected_type.is_none() {
                    items.extend(nxd_completion_items());
                }
                items
            });

        Ok(Some(CompletionResponse::Array(items)))
    }

    async fn hover(&self, params: HoverParams) -> Result<Option<Hover>> {
        let text_document_position = params.text_document_position_params;

        let uri = text_document_position.text_document.uri;

        let position = text_document_position.position;

        let Some(source) = self.documents.get(&uri).await else {
            return Ok(None);
        };

        let line = position.line + 1;

        let Some(line_text) = source.lines().nth(position.line as usize) else {
            return Ok(None);
        };

        let column = scalar_column(line_text, position.character);

        let info = hover_at(&source, line, column);

        Ok(info.map(hover_info_to_lsp))
    }

    async fn semantic_tokens_full(
        &self,
        params: SemanticTokensParams,
    ) -> Result<Option<SemanticTokensResult>> {
        let uri = params.text_document.uri;

        let Some(source) = self.documents.get(&uri).await else {
            return Ok(None);
        };

        let tokens = nxd_semantic_tokens(&source);

        Ok(Some(SemanticTokensResult::Tokens(tokens)))
    }
}
