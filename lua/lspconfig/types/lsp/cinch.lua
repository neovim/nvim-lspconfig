---@meta

---@class _.lspconfig.settings.cinch.Cinch.Lsp
---Separate command arguments, passed without a shell.
---
---```lua
---default = {}
---```
---@field args? string[]
---Path to an executable that speaks LSP over stdio. For a Cinch compiler, set `cinch.lsp.args` to `["lsp"]`. An empty path uses the bundled launcher.
---
---```lua
---default = ""
---```
---@field command? string
---```lua
---default = "off"
---```
---@field trace? "off"|"messages"|"verbose"

---@class _.lspconfig.settings.cinch.Cinch
---@field lsp? _.lspconfig.settings.cinch.Cinch.Lsp

---@class lspconfig.settings.cinch
---@field cinch? _.lspconfig.settings.cinch.Cinch
