---@brief
---
--- https://cooklang.org/cli/commands/lsp/
---
--- `cook lsp`, a language server for the cook recipe markup language
---@type vim.lsp.Config
return {
  cmd = { 'cook', 'lsp' },
  filetypes = { 'cook' },
  root_markers = { '.git' },
}
