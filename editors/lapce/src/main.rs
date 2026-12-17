use anyhow::Result;
use lapce_plugin::{
    psp_types::{
        lsp_types::{
            request::Initialize,
            DocumentFilter,
            DocumentSelector,
            InitializeParams,
            MessageType,
            Url,
        },
        Request,
    },
    register_plugin,
    LapcePlugin,
    PLUGIN_RPC,
};
use serde_json::Value;

#[derive(Default)]
struct NxdPlugin;

register_plugin!(NxdPlugin);

fn initialize(params: InitializeParams) -> Result<()> {
    let document_selector: DocumentSelector = vec![DocumentFilter {
        language: None,
        pattern: Some("**/*.nxd".to_string()),
        scheme: None,
    }];

    let mut server_path = "nxdlang_lsp".to_string();
    let mut server_args = Vec::new();

    if let Some(options) = params.initialization_options.as_ref() {
        if let Some(lsp) = options.get("lsp") {
            if let Some(path) = lsp.get("serverPath").and_then(Value::as_str) {
                if !path.is_empty() {
                    server_path = path.to_string();
                }
            }

            if let Some(args) = lsp.get("serverArgs").and_then(Value::as_array) {
                server_args = args
                    .iter()
                    .filter_map(Value::as_str)
                    .map(str::to_string)
                    .collect();
            }
        }
    }

    let server_uri = Url::parse(&format!("urn:{server_path}"))?;

    PLUGIN_RPC.start_lsp(
        server_uri,
        server_args,
        document_selector,
        params.initialization_options,
    )?;

    Ok(())
}

impl LapcePlugin for NxdPlugin {
    fn handle_request(&mut self, _id: u64, method: String, params: Value) {
        if method == Initialize::METHOD {
            match serde_json::from_value::<InitializeParams>(params) {
                Ok(params) => {
                    if let Err(error) = initialize(params) {
                        let _ = PLUGIN_RPC.window_show_message(
                            MessageType::ERROR,
                            format!("NXD Volt initialization failed: {error}"),
                        );
                    }
                }
                Err(error) => {
                    let _ = PLUGIN_RPC.window_show_message(
                        MessageType::ERROR,
                        format!("Invalid initialization parameters: {error}"),
                    );
                }
            }
        }
    }
}