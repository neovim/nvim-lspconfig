---@brief
---
--- https://github.com/bird-chinese-community/BIRD-LSP
---
--- Language server for BIRD 2 and BIRD 3 routing configurations.
--- Install with `npm install -g @birdcc/cli`.
---
--- [BIRD.nvim](https://github.com/bird-chinese-community/BIRD.nvim) detects
--- `bird.conf` and related files as `bird2`. For other paths use `:setfiletype bird2`.

---@type vim.lsp.Config
return {
  cmd = { 'birdcc', 'lsp', '--stdio' },
  filetypes = { 'bird2' },
  root_markers = { 'bird.config.json', 'birdcc.config.json', '.git' },
}
