---@brief
---
--- https://cinch.systems/
---
--- Cinch is a strict functional language with dependent and refinement types, row-typed effects,
--- linear ownership, and native LLVM compilation without a garbage collector.
---
--- https://github.com/iand675/cinch
---
--- Cinch does not yet have a corresponding filetype built-in to Neovim.
--- Add cinch as a recognized filetype by adding a vim.filetype.add declaration to your init.lua:
---
--- ```lua
--- vim.filetype.add {
---   extension = {
---     cinch = "cinch",
---     core = function(_, bufnr)
---       local first = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ''
---       if first:match('^core %d+%s*$') then
---         return 'cinch-core'
---       end
---     end,
---   }
--- }
-- ```

---@type vim.lsp.Config
return {
  cmd = { 'cinch', 'lsp' },
  filetypes = { 'cinch', 'cinch-core' },
  root_markers = { '.git', 'package.toml', '.cinchlock' },
}
