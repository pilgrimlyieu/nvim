-- Run after the stock ftplugins so their undo commands are already installed.
local undo = { "setlocal spell< foldexpr<" }
-- Leaving Markdown stops this note's rendering without loading the plugin.
undo[#undo + 1] = [[call luaeval("package.loaded['render-markdown'] and require('render-markdown').buf_disable()")]]
for _, key in ipairs({
  "autoformat",
  "snacks_indent",
  "snacks_scope",
  "minihipatterns_disable",
}) do
  local value = vim.b[key]
  undo[#undo + 1] = value == nil and ("unlet! b:" .. key) or ("let b:%s = %s"):format(key, vim.fn.string(value))
end
undo[#undo + 1] = ("call v:lua.vim.diagnostic.enable(%s, {'bufnr': 0})"):format(
  vim.diagnostic.is_enabled({ bufnr = 0 }) and "v:true" or "v:false"
)
vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "") .. table.concat(undo, " | ")

local line_count = vim.api.nvim_buf_line_count(0)
local file_size = vim.fn.getfsize(vim.api.nvim_buf_get_name(0))
local large = line_count > (vim.g.markdown_large_line_threshold or 1000)
  or file_size > (vim.g.markdown_large_size_threshold or 80 * 1024)

vim.opt_local.spell = true
if large then
  vim.b.snacks_indent = false
  vim.b.snacks_scope = false
  vim.b.minihipatterns_disable = true
  -- An explicit false expression disables folds and survives LazyVim's
  -- default-only FileType setup. Literal "0" equals Neovim's global default.
  vim.opt_local.foldexpr = "v:false"
end

vim.b.autoformat = false
vim.diagnostic.enable(false, { bufnr = 0 })
