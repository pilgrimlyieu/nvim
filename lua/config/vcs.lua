local M = {}

---@param path string?
---@return string?
local function normalize(path)
  if not path or path == "" then
    return nil
  end
  return vim.fs.normalize(path)
end

---@param opts table?
---@return string?
local function start_path(opts)
  opts = opts or {}

  if opts.path then
    return normalize(opts.path)
  end

  local buf = opts.buf
  if buf == nil or buf == 0 then
    buf = vim.api.nvim_get_current_buf()
  end

  if vim.api.nvim_buf_is_valid(buf) then
    local name = vim.api.nvim_buf_get_name(buf)
    if vim.bo[buf].buftype == "" and name ~= "" then
      local stat = vim.uv.fs_stat(name)
      if stat and stat.type == "file" then
        return normalize(vim.fs.dirname(name))
      end
      return normalize(name)
    end
  end

  return normalize(vim.fn.getcwd())
end

-- The nearest repository is the project boundary. A parent JJ worktree must
-- not claim an independent Git repository nested inside it.
local function repository(opts)
  local path = start_path(opts)
  return path and vim.fs.root(path, { { ".jj", ".git" } }) or nil
end

---@param opts table?
---@return string?
function M.jj_root(opts)
  local root = repository(opts)
  return root and vim.uv.fs_stat(root .. "/.jj") and root or nil
end

---@param opts table?
---@return string?
function M.git_root(opts)
  local root = repository(opts)
  return root and vim.uv.fs_stat(root .. "/.git") and root or nil
end

---@param opts table?
---@return boolean
function M.is_jj(opts)
  return M.jj_root(opts) ~= nil
end

---@param opts table?
---@return boolean
function M.is_git(opts)
  return M.git_root(opts) ~= nil
end

---@param opts table?
---@return boolean
function M.is_git_only(opts)
  return M.is_git(opts) and not M.is_jj(opts)
end

---@param opts table?
---@return string?
function M.root(opts)
  return repository(opts) or start_path(opts)
end

---Shared keys resolve the current project when invoked, never at startup.
function M.setup_keymaps()
  local jj = require("config.jj")
  local function git(method)
    return function()
      return Snacks.picker[method]({ cwd = M.git_root({ buf = 0 }) or vim.fn.getcwd() })
    end
  end
  local keys = {
    {
      "<leader>gg",
      function()
        Snacks.lazygit({ cwd = M.git_root({ buf = 0 }) or vim.fn.getcwd() })
      end,
      jj.picker("status"),
      "VCS UI (root)",
    },
    { "<leader>gG", Snacks.lazygit, jj.cmd("log"), "VCS UI (cwd) / JJ Log" },
    { "<leader>gl", git("git_log"), jj.cmd("log"), "VCS Log" },
    { "<leader>gL", Snacks.picker.git_log, jj.cmd("log", { revisions = "all()" }), "Git Log (cwd) / JJ Log All" },
    { "<leader>gb", git("git_log_line"), jj.annotate("line"), "VCS Line History" },
    { "<leader>gf", git("git_log_file"), jj.picker("file_history"), "VCS File History" },
    {
      "<leader>gB",
      function()
        Snacks.gitbrowse()
      end,
      jj.browse,
      "VCS Browse",
      { "n", "x" },
    },
  }
  for _, key in ipairs(keys) do
    vim.keymap.set(key[5] or "n", key[1], function()
      return (M.is_jj({ buf = 0 }) and key[3] or key[2])()
    end, { desc = key[4], silent = true })
  end
end

return M
