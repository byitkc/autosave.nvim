-- autosave.lua
-- Simple Neovim plugin to auto-save when leaving a window

local M = {}

-- Default configuration
local config = {
  enabled = true,
  events = { "WinLeave", "FocusLost" }, -- Save on window leave and focus lost
  exclude_filetypes = { "gitcommit", "gitrebase", "oil" }, -- Don't auto-save these
}

-- Function to check if buffer should be saved
local function should_save(bufnr)
  -- Don't save if buffer is not modifiable
  if not vim.api.nvim_buf_get_option(bufnr, "modifiable") then
    return false
  end

  -- Don't save if buffer is not modified
  if not vim.api.nvim_buf_get_option(bufnr, "modified") then
    return false
  end

  -- Don't save if no filename
  local filename = vim.api.nvim_buf_get_name(bufnr)
  if filename == "" then
    return false
  end

  -- Don't save excluded filetypes
  local filetype = vim.api.nvim_buf_get_option(bufnr, "filetype")
  for _, ft in ipairs(config.exclude_filetypes) do
    if filetype == ft then
      return false
    end
  end

  return true
end

-- Function to save buffer
local function save_buffer()
  local bufnr = vim.api.nvim_get_current_buf()
  
  if should_save(bufnr) then
    local ok, err = pcall(vim.cmd, "silent! write")
    if not ok then
      vim.notify("AutoSave: Failed to save - " .. err, vim.log.levels.WARN)
    end
  end
end

-- Setup function
function M.setup(opts)
  -- Merge user config with defaults
  config = vim.tbl_deep_extend("force", config, opts or {})

  if not config.enabled then
    return
  end

  -- Create autocommand group
  local group = vim.api.nvim_create_augroup("AutoSave", { clear = true })

  -- Create autocommands for specified events
  vim.api.nvim_create_autocmd(config.events, {
    group = group,
    callback = save_buffer,
    desc = "Auto-save on window leave",
  })
end

-- Toggle auto-save on/off
function M.toggle()
  config.enabled = not config.enabled
  if config.enabled then
    M.setup(config)
    vim.notify("AutoSave: Enabled", vim.log.levels.INFO)
  else
    vim.api.nvim_clear_autocmds({ group = "AutoSave" })
    vim.notify("AutoSave: Disabled", vim.log.levels.INFO)
  end
end

return M
