use zed_extension_api as zed;

struct NxdExtension;

impl zed::Extension for NxdExtension {
    fn new() -> Self {
        Self
    }

    fn language_server_command(
        &mut self,
        _language_server_id: &zed::LanguageServerId,
        worktree: &zed::Worktree,
    ) -> zed::Result<zed::Command> {
        let binary = worktree
            .which("nxdlang_lsp")
            .ok_or("NXD language server not found in PATH")?;

        Ok(zed::Command {
            command: binary,
            args: vec![],
            env: vec![],
        })
    }
}

zed::register_extension!(NxdExtension);
