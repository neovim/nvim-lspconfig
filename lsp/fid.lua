---@brief
---
--- https://fid-lang.org
---
--- Fid is a self-hosting systems programming language whose compiler writes
--- executables directly, with no LLVM, assembler, or linker.
--- https://github.com/pledgeandgrow/fid
---
--- `fid lsp` is the language server (JSON-RPC over stdio). The `.fd` filetype
--- is `fides` (see https://github.com/pledgeandgrow/fid/tree/main/editors/neovim).

---@type vim.lsp.Config
return {
  cmd = { 'fid', 'lsp' },
  filetypes = { 'fides' },
  root_markers = { 'ark.toml', '.git' },
}
