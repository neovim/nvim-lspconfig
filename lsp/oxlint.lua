--- @brief
---
--- https://github.com/oxc-project/oxc
--- https://oxc.rs/docs/guide/usage/linter.html
---
--- `oxlint` is a linter for JavaScript / TypeScript supporting over 500 rules from ESLint and its popular plugins.
--- It also supports linting framework files (Vue, Svelte, Astro) by analyzing their <script> blocks.
--- It can be installed via `npm`:
---
--- ```sh
--- npm i -g oxlint
--- ```
---
--- or used as a part of Vite+ through `lint` field in vite.config.ts: https://github.com/oxc-project/oxc/pull/20214
--- The config looks for project-local `oxlint` or `vp` first, then checks PATH.
--- When using `vp`, the server starts with `vp lint --lsp`.
---
--- Type-aware linting will automatically be enabled if `tsgolint` exists in your
--- path and your `.oxlintrc.json` contains the string "typescript".
---
--- The default `on_attach` function provides an `:LspOxlintFixAll` command which
--- can be used to fix all fixable diagnostics. See the `eslint` config entry for
--- an example of how to use this to automatically fix all errors on write.
local util = require 'lspconfig.util'

local function oxlint_conf_mentions_typescript(root_dir)
  local fn = vim.fs.joinpath(root_dir, '.oxlintrc.json')
  for line in io.lines(fn) do
    if line:find('typescript') then
      return true
    end
  end
  return false
end

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = { 'oxlint', '--lsp' }
    if (config or {}).root_dir then
      for _, name in ipairs { 'oxlint', 'vp' } do
        local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', name)
        if vim.fn.executable(local_cmd) == 1 then
          cmd = name == 'vp' and { local_cmd, 'lint', '--lsp' } or { local_cmd, '--lsp' }
          return vim.lsp.rpc.start(cmd, dispatchers)
        end
      end
    end
    if vim.fn.executable('oxlint') == 0 and vim.fn.executable('vp') == 1 then
      cmd = { 'vp', 'lint', '--lsp' }
    end
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,
  filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'vue',
    'svelte',
    'astro',
  },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)

    local lock_files = { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock', 'deno.lock' }
    -- The lock files have equal priority, above `.git`.
    local workspace_markers = vim.fn.has('nvim-0.11.3') == 1 and { lock_files, { '.git' } }
      or vim.list_extend(lock_files, { '.git' })

    local config_files = { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' }
    -- The config files have equal priority, above package.json and vite.config.ts.
    local root_markers = util.insert_package_json(
      vim.fn.has('nvim-0.11.3') == 1 and { config_files } or config_files,
      { 'oxlint', 'vite%-plus' },
      fname
    )
    -- find vite plus config with lint field
    root_markers = util.root_markers_with_field(
      root_markers,
      { 'vite.config.ts' },
      { 'vite%-plus', 'lint:' },
      fname,
      'all'
    )
    -- Search each marker in all parent directories before the next marker, as `root_markers` does.
    local root = vim.fs.root(fname, root_markers)
    -- One server lints every package of a monorepo and resolves nested config files itself, so
    -- start it from the workspace root to avoid spawning one server per package.
    on_dir(root and (vim.fs.root(root, workspace_markers) or root))
  end,
  on_attach = function(client, bufnr)
    vim.api.nvim_buf_create_user_command(bufnr, 'LspOxlintFixAll', function()
      client:exec_cmd({
        title = 'Apply Oxlint automatic fixes',
        command = 'oxc.fixAll',
        arguments = { { uri = vim.uri_from_bufnr(bufnr) } },
      })
    end, {
      desc = 'Apply Oxlint automatic fixes',
    })
  end,
  settings = {
    -- run = 'onType',
    -- configPath = nil,
    -- tsConfigPath = nil,
    -- unusedDisableDirectives = 'allow',
    -- typeAware = false,
    -- disableNestedConfig = false,
    -- fixKind = 'safe_fix',
  },
  before_init = function(init_params, config)
    local settings = config.settings or {}
    local has_tsgolint = vim.fn.executable('tsgolint') == 1
    if not has_tsgolint and (config or {}).root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', 'tsgolint')
      has_tsgolint = vim.fn.executable(local_cmd) == 1
    end
    if settings.typeAware == nil and has_tsgolint then
      local ok, res = pcall(oxlint_conf_mentions_typescript, config.root_dir)
      if ok and res then
        settings = vim.tbl_extend('force', settings, { typeAware = true })
      end
    end
    local init_options = config.init_options or {}
    init_options.settings = vim.tbl_extend('force', init_options.settings or {} --[[@as table]], settings)

    init_params.initializationOptions = init_options
  end,
}
