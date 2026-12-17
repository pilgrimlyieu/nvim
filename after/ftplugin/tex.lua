-- Global spelllang already defines the note languages.
vim.opt_local.spell = true
vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "") .. "setlocal spell<"
