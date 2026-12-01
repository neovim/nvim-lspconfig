---@brief
---
--- https://github.com/blopker/codebook
---
---  An unholy spell checker for code.
---
--- `codebook-lsp` can be installed by following the instructions [here](https://github.com/blopker/codebook/blob/main/README.md#installation).
---
--- The default `cmd` assumes that the `codebook-lsp` binary can be found in `$PATH`.
---

---@type vim.lsp.Config
return {
  cmd = { 'codebook-lsp', 'serve' },
  filetypes = {
    'astro',
    'bash',
    'c',
    'cs',
    'cpp',
    'css',
    'dart',
    'elixir',
    'erlang',
    'gitcommit',
    'go',
    'haskell',
    'hcl',
    'html',
    'java',
    'javascript',
    'javascriptreact',
    'just',
    'tex',
    'lua',
    'markdown',
    'nix',
    'ocaml',
    'odin',
    'php',
    'text',
    'python',
    'r',
    'ruby',
    'rust',
    'svelte',
    'swift',
    'text',
    'toml',
    'typescript',
    'typescriptreact',
    'typst',
    'vhdl',
    'vue',
    'yaml',
    'zig',
  },
  root_markers = { '.git', 'codebook.toml', '.codebook.toml' },
}
