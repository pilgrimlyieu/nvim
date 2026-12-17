vim.opt_local.iskeyword:append("-")
vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "")
  .. "call v:lua.vim.treesitter.stop(0) | setlocal iskeyword<"
  .. " | call map(win_findbuf(bufnr()), {_, win -> win_execute(win, 'setlocal foldexpr< foldmethod<')})"
