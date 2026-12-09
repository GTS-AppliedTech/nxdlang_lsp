mod completion;
mod diagnostics;
mod documents;
mod highlighting;
mod hover;
mod server;

use tower_lsp_server::{LspService, Server};

use server::Backend;

#[tokio::main]
async fn main() {
    let stdin = tokio::io::stdin();
    let stdout = tokio::io::stdout();

    let (service, socket) = LspService::new(Backend::new);

    Server::new(stdin, stdout, socket).serve(service).await;
}
