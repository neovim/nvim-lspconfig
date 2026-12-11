---@brief
---
--- https://github.com/haskell/haskell-language-server
---
--- Haskell Language Server
---
--- If you are using HLS 1.9.0.0, enable the language server to launch on Cabal files as well:
---
--- ```lua
--- vim.lsp.config('hls', {
---   filetypes = { 'haskell', 'lhaskell', 'cabal' },
--- })
--- ```
---
--- If you want to override the default formatters provided by HLS, you can do so like so:
--- ```lua
--  settings = {
--    haskell = {
--      formattingProvider = 'ormolu',
--      cabalFormattingProvider = 'cabal-gild',
--    },
--  },
--- ```
--- See: https://haskell-language-server.readthedocs.io/en/stable/features.html#formatting

local util = require 'lspconfig.util'

---@type vim.lsp.Config
return {
  cmd = { 'haskell-language-server-wrapper', '--lsp' },
  filetypes = { 'haskell', 'lhaskell' },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    on_dir(util.root_pattern('hie.yaml', 'stack.yaml', 'cabal.project', '*.cabal', 'package.yaml')(fname))
  end,
}
