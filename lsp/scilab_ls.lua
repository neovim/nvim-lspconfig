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
---     start_timeout = 5000,
---     after_banner_wait = 100
---   }
--- })
--- ```
---
--- None of the described parameters are mandatory.
--- Default behaviour is to launch a new Scilab instance on a free port.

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

  vim.wait(launch.start_timeout, function()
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

local function cmd(dispatchers)
  local settings = vim.tbl_deep_extend('force', {
    launch_scilab = {
      enable = true,
      command = { 'scilab-cli' },
      start_timeout = 5000,
      after_banner_wait = 100,
    },
  }, vim.lsp.config.scilab_ls) --[[@as _.lspconfig.settings.scilab_ls]]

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
