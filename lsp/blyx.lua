---@brief
---
--- https://github.com/Rahulchaube1/blyxxxx
---
--- The [Blyx CLI](https://www.blyx-lang.space/download) includes the language server.
--- Install `blyx` on your PATH. To recognize `.blyx` files, add this in your init file:
---
--- ```lua
--- vim.filetype.add({ extension = { blyx = 'blyx' } })
--- ```

---@type vim.lsp.Config
return {
  cmd = { 'blyx', 'lsp' },
  filetypes = { 'blyx' },
  root_markers = { 'Blyx.toml', '.git' },
}
