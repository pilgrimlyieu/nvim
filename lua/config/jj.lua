---Project-local jj.nvim integration.
local M = {}

---@alias ConfigJjOptsProvider jj.cmd.opts|nil
---@alias ConfigJjDiffOpts jj.diff.current_opts|jj.diff.revision_opts|jj.diff.revisions_opts|jj.diff.diff_opts|nil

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

return M
