-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.o.background = "dark"

vim.o.guifont = "JetBrainsMono Nerd Font,微软雅黑:h15"

vim.o.breakindent = true
vim.o.showbreak = " ↪"

vim.g.snacks_animate = false
vim.g.trouble_lualine = false

vim.g.lazyvim_lua_lsp = "emmylua_ls"
vim.g.lazyvim_python_lsp = "ty"
vim.g.lazyvim_ts_lsp = "tsc"

-- Uncomment to disable snippet usage statistics; restart Neovim to apply.
-- vim.g.config_snippet_usage = false

vim.o.exrc = true
vim.o.spelllang = "en_us,cjk"
vim.o.wrap = true
vim.o.shiftwidth = 4
vim.o.scrolloff = 8
vim.o.scrolloffpad = 1
vim.o.tabstop = 4
vim.o.listchars = "tab:>!,trail:·,nbsp:␣"
vim.o.mouse = ""

-- LazyVim's `fillchars.diff = "╱"` is drawn in the normal foreground over the
-- DiffDelete background. Keep fillers blank; they carry no information.
vim.opt.fillchars:append("diff: ")

if vim.fn.has("win32") == 1 then
  vim.o.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  vim.o.shellcmdflag =
    "-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';Remove-Alias -Force -ErrorAction SilentlyContinue tee;"
  vim.o.shellredir = '2>&1 | ForEach-Object { "$_" } | Out-File %s; exit $LastExitCode'
  vim.o.shellpipe = '2>&1 | ForEach-Object { "$_" } | tee %s; exit $LastExitCode'
  vim.o.shellquote = ""
  vim.o.shellxquote = ""
end

-- mason.nvim only prepends its bin dir to PATH once it loads, which is now
-- deferred past the first frame. Plugins that spawn servers at FileType time
-- (e.g. rustaceanvim -> rust-analyzer) need the correct binaries resolvable
-- earlier, so mirror mason's PATH setup here.
do
  local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
  if vim.uv.fs_stat(mason_bin) then
    vim.env.PATH = mason_bin .. (vim.fn.has("win32") == 1 and ";" or ":") .. vim.env.PATH
  end
end

require("config/clipboard")
if vim.g.neovide then
  require("config/neovide")
end
