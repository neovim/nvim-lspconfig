---@brief
--- https://github.com/anomalyco/blood
---
--- `blood lsp` — language server shipped with the Blood compiler toolchain.
--- Read-only today: diagnostics, hover, definition, document/workspace
--- symbols, and folding ranges; no completion, rename, references, or
--- formatting.
---@type vim.lsp.Config
return {
  cmd = { 'blood', 'lsp' },
  filetypes = { 'blood' },
  root_markers = { 'workspace.blood', 'package.blood', '.git' },
  workspace_required = false,
  settings = {},
  init_options = {},
}
