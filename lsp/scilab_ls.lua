--- @brief
---
--- https://gitlab.com/scilab/scilab
---
--- Integrated LSP server of Scilab, a FOSS software for numerical computation
---
--- Connects to a running LSP on a specified port or
--- launches a new scilab instance with a language server enabled.
---
--- Configure with `port` and `launch_scilab` parameters:
--- ```lua
--- vim.lsp.config("scilab_ls", {
---   port = 50000,
---   launch_scilab = {
---     enable = true,
---     command = { "scilab-cli" },
---     after_banner_wait = 100
---   }
--- })
--- ```
---
--- None of the described parameters are mandatory.
--- Default behaviour is to launch a new Scilab instance on a free port.

--- @class _.lspconfig.settings.scilab_ls : vim.lsp.Config
--- Port to bind the LSP listener to.
--- Leave nil to use a random free port.
--- @field port integer?
--- Settings for scilab launch.
--- @field launch_scilab _.lspconfig.settings.scilab_ls.LaunchScilab?

--- @class _.lspconfig.settings.scilab_ls.LaunchScilab
--- Launch the scilab executable or not. Defaults to true.
--- @field enable boolean?
--- Command to execute to start the lsp.
--- Defaults to { "scilab-cli" }.
---
--- '-lsp' is appended afterwards with a selected port,
--- and the banner print (suppressed by '-nb') is used to
--- indicate server startup.
---
--- Therefore, command must not contain
--- either '-lsp' or '-nb' in the argument list.
--- @field command string[]?
--- Additional time to wait after the startup banner is printed.
--- In milliseconds. Defaults to 100.
--- @field after_banner_wait integer? milliseconds

--- @param port integer
--- @param launch _.lspconfig.settings.scilab_ls.LaunchScilab
local function launch_scilab(port, launch)
  local command = launch.command --[[@as string[] ]]

  assert(not vim.tbl_contains(command, '-lsp'), 'command must not have -lsp set')
  assert(
    not vim.tbl_contains(command, '-nb'),
    'command must not have -nb set as the logo is used for startup indication'
  )
  command = vim.list_extend({}, command)
  vim.list_extend(command, { '-lsp', tostring(port) })

  local printed_logo = false
  local obj = vim.system(command, {
    stdin = true,
    text = true,
    stdout = function(err)
      assert(not err, err)
      printed_logo = true
    end,
  })

  vim.wait(20000, function()
    -- give scilab some time to start
    return printed_logo or obj:is_closing()
  end)

  if printed_logo then
    -- wait some more time as the startup banner isn't
    -- a reliable indication of language server startup
    vim.wait(launch.after_banner_wait)
  end
end

--- @return integer port A free port
local function free_port()
  local srv = vim.uv.new_tcp()
  assert(srv)
  srv:bind('127.0.0.1', 0)
  local port = srv:getsockname().port
  srv:close()
  return port
end

local function cmd(dispatchers, config)
  local settings = vim.tbl_deep_extend('force', {
    launch_scilab = {
      enable = true,
      command = { 'scilab-cli' },
      after_banner_wait = 100,
    },
  }, config) --[[@as _.lspconfig.settings.scilab_ls]]

  if settings.port == nil then
    settings.port = free_port()
  end

  if settings.launch_scilab.enable then
    launch_scilab(settings.port, settings.launch_scilab)
  end

  return vim.lsp.rpc.connect('127.0.0.1', settings.port)(dispatchers)
end

---@type vim.lsp.Config
return {
  cmd = cmd,
  filetypes = { 'scilab' },
  root_markers = { '.git' },
}
