---@brief
---
--- https://taplo.tamasfe.dev/cli/usage/language-server.html
---
--- WARNING: `taplo` is no longer maintained, consider setting up [tombi](#tombi) instead.
---
--- Language server for Taplo, a TOML toolkit.
---
--- `taplo-cli` can be installed via `cargo`:
--- ```sh
--- cargo install --features lsp --locked taplo-cli
--- ```

---@type vim.lsp.Config
return {
  cmd = { 'taplo', 'lsp', 'stdio' },
  filetypes = { 'toml' },
  root_markers = { '.taplo.toml', 'taplo.toml', '.git' },
  on_init = function()
    vim.deprecate('taplo', 'tombi', '3.0.0', 'nvim-lspconfig', false)
  end,
}
