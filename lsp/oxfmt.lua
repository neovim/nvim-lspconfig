--- @brief
---
--- https://github.com/oxc-project/oxc
--- https://oxc.rs/docs/guide/usage/formatter.html
---
--- `oxfmt` is a Prettier-compatible code formatter that supports multiple languages
--- including JavaScript, TypeScript, JSON, YAML, HTML, CSS, Markdown, and more.
--- It can be installed via `npm`:
---
--- ```sh
--- npm i -g oxfmt
--- ```
---
--- or used as a part of Vite+ through `fmt` field in `vite.config.ts`: https://github.com/oxc-project/oxc/pull/20197

local util = require 'lspconfig.util'

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = 'oxfmt'
    if (config or {}).root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', cmd)
      if vim.fn.executable(local_cmd) == 1 then
        cmd = local_cmd
      end
    end
    return vim.lsp.rpc.start({ cmd, '--lsp' }, dispatchers)
  end,
  filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'toml',
    'json',
    'jsonc',
    'json5',
    'yaml',
    'html',
    'vue',
    'handlebars',
    'css',
    'scss',
    'less',
    'graphql',
    'markdown',
    'svelte',
    'astro',
  },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)

    local lock_files = { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock', 'deno.lock' }
    -- The lock files have equal priority, above `.git`.
    local workspace_markers = vim.fn.has('nvim-0.11.3') == 1 and { lock_files, { '.git' } }
      or vim.list_extend(lock_files, { '.git' })

    -- The buffer uses Oxfmt if a `.oxfmtrc.json` / `.oxfmtrc.jsonc` / `oxfmt.config.ts`
    -- (or `package.json` / `vite.config.ts` fallback) exists above it.
    local config_files = { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts' }
    -- The config files have equal priority, above package.json and vite.config.ts.
    local root_markers = util.insert_package_json(
      vim.fn.has('nvim-0.11.3') == 1 and { config_files } or config_files,
      { 'oxfmt', 'vite%-plus' },
      fname
    )
    -- Find vite plus config with fmt field
    root_markers = util.root_markers_with_field(
      root_markers,
      { 'vite.config.ts' },
      { 'vite%-plus', 'fmt:' },
      fname,
      'all'
    )
    -- Search each marker in all parent directories before the next marker, as `root_markers` does.
    local root = vim.fs.root(fname, root_markers)
    -- Check if the buffer is using Oxfmt
    if not root then
      return
    end

    -- Oxfmt resolves configuration by walking upward and using the nearest config file to the
    -- file being processed, so one server formats every package of a monorepo. Start it from the
    -- workspace root to avoid spawning one server per package.
    on_dir(vim.fs.root(root, workspace_markers) or root)
  end,
}
