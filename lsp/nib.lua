---@brief
---
--- https://github.com/manic-systems/nib
---
--- A linter and language server for Nix

---@type vim.lsp.Config
return {
  cmd = { 'nib', 'lsp' },
  filetypes = { 'nix' },
  root_markers = { 'nib.toml', 'flake.nix', '.git' },
}
