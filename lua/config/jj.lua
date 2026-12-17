---Project-local jj.nvim integration.
local M = {}

---@alias ConfigJjOptsProvider jj.cmd.opts|nil
---@alias ConfigJjDiffOpts jj.diff.current_opts|jj.diff.revision_opts|jj.diff.revisions_opts|jj.diff.diff_opts|nil

local floating_lifecycle_patched = false
local augroup = vim.api.nvim_create_augroup("config_jj", { clear = true })

-- jj.nvim executes in the window's cwd; enter the current file's repository
-- through Neovim's public window-local directory command before each action.
local function in_repository(action)
  return function()
    local root = require("config.vcs").jj_root({ buf = 0 })
    if not root then
      vim.notify("Current file is not in a JJ repository", vim.log.levels.WARN)
      return
    end
    vim.cmd.lcd(vim.fn.fnameescape(root))
    return action()
  end
end

---@param method string
---@param opts? ConfigJjOptsProvider
---@return fun()
function M.cmd(method, opts)
  return in_repository(function()
    require("jj.cmd")[method](opts)
  end)
end

---@param method string
---@param opts? ConfigJjDiffOpts
---@return fun()
function M.diff(method, opts)
  return in_repository(function()
    require("jj.diff")[method](opts)
  end)
end

---@param method string
---@return fun()
function M.picker(method)
  return in_repository(function()
    require("jj.picker")[method]()
  end)
end

---@param method string
---@return fun()
function M.annotate(method)
  return in_repository(function()
    require("jj.annotate")[method]()
  end)
end

M.browse = in_repository(function()
  return require("jj.browse").browse()
end)

---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param desc string
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

function M.install_keymaps()
  require("config.vcs").setup_keymaps()

  map("n", "<leader>jd", M.cmd("describe"), "JJ Describe")
  map("n", "<leader>jl", M.cmd("log"), "JJ Log")
  map("n", "<leader>jL", M.cmd("log", { revisions = "all()" }), "JJ Log All")
  map("n", "<leader>jn", M.cmd("new", { show_log = true }), "JJ New")
  map("n", "<leader>je", M.cmd("edit"), "JJ Edit")
  map("n", "<leader>jr", M.cmd("rebase"), "JJ Rebase")
  map("n", "<leader>jS", M.cmd("squash"), "JJ Squash")
  map("n", "<leader>ju", M.cmd("undo"), "JJ Undo")
  map("n", "<leader>jy", M.cmd("redo"), "JJ Redo")
  map("n", "<leader>jA", M.cmd("abandon"), "JJ Abandon")
  map("n", "<leader>jf", M.cmd("fetch"), "JJ Fetch")
  map("n", "<leader>jp", M.cmd("push"), "JJ Push")
  map("n", "<leader>jP", M.cmd("open_pr"), "JJ Open PR")
  map("n", "<leader>jbc", M.cmd("bookmark_create"), "JJ Bookmark Create")
  map("n", "<leader>jbm", M.cmd("bookmark_move"), "JJ Bookmark Move")
  map("n", "<leader>jbt", M.cmd("bookmark_track"), "JJ Bookmark Track")
  map("n", "<leader>jbf", M.cmd("bookmark_forget"), "JJ Bookmark Forget")
  map("n", "<leader>jbd", M.cmd("bookmark_delete"), "JJ Bookmark Delete")

  map("n", "<leader>jhd", M.diff("open_vdiff"), "JJ Diff This")
  map("n", "<leader>jhD", M.diff("open_hdiff"), "JJ Diff This Horizontal")

  map("n", "<leader>js", M.picker("status"), "JJ Status")
  map("n", "<leader>jc", M.picker("conflict"), "JJ conflicts")
  map("n", "<leader>jC", M.picker("conflict_sections"), "JJ conflict sections")

  map("n", "<leader>ja", M.annotate("file"), "JJ Annotate File")
end

function M.init()
  vim.api.nvim_create_autocmd("User", {
    group = augroup,
    pattern = "LazyVimKeymaps",
    callback = function()
      vim.schedule(M.install_keymaps)
    end,
  })
end

local function close_windows_for_buf(buf, force)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    pcall(vim.api.nvim_win_close, win, force ~= false)
  end
end

local function patch_floating_lifecycle()
  if floating_lifecycle_patched then
    return
  end
  local terminal = require("jj.ui.terminal")
  local buffer = require("jj.core.buffer")
  local window = require("jj.core.window")
  local close_buffer, run_floating = buffer.close, terminal.run_floating

  -- A wipe can leave an empty window with no listed buffers (neovim/neovim#12895).
  -- So close windows first.
  buffer.close = function(buf, force)
    close_windows_for_buf(buf, force)
    return close_buffer(buf, force)
  end

  -- Native summary diffs keep their tooltip open; replacing the log should
  -- dismiss it so the new detail is the only remaining floating view.
  terminal.run_floating = function(cmd, keymaps, opts)
    local origin = window.get_origin()
    terminal.close_tooltip()
    if terminal.state.floating_buf then
      terminal.close_floating_buffer()
      if origin then
        window.enter(nil, origin)
      end
    end
    return run_floating(cmd, keymaps, opts)
  end
  floating_lifecycle_patched = true
end

---@param opts jj.Config
function M.setup(opts)
  require("jj").setup(opts)
  patch_floating_lifecycle()
end

return M
