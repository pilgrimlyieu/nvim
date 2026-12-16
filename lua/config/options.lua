-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.o.background = "dark"

vim.o.guifont = "JetBrainsMono Nerd Font,微软雅黑:h15"

vim.o.breakindent = true
vim.o.showbreak = " ↪"

vim.g.snacks_animate = false
vim.g.trouble_lualine = false

vim.g.lazyvim_python_lsp = "ty"
vim.g.lazyvim_ts_lsp = "tsc"

-- Uncomment to disable snippet usage statistics; restart Neovim to apply.
-- vim.g.config_snippet_usage = false

local opt = vim.opt

opt.exrc = true
opt.spelllang = "en_us,cjk"
opt.wrap = true
opt.shiftwidth = 4
opt.scrolloff = 8
opt.scrolloffpad = 1
opt.tabstop = 4
opt.list = true
opt.listchars = { tab = ">!", trail = "·", nbsp = "␣" }
opt.mouse = ""

-- LazyVim's `fillchars.diff = "╱"` is drawn in the normal foreground over the
-- DiffDelete background. Keep fillers blank; they carry no information.
opt.fillchars:append({ diff = " " })

if vim.fn.has("win32") == 1 then
  opt.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  opt.shellcmdflag =
    "-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';Remove-Alias -Force -ErrorAction SilentlyContinue tee;"
  opt.shellredir = '2>&1 | ForEach-Object { "$_" } | Out-File %s; exit $LastExitCode'
  opt.shellpipe = '2>&1 | ForEach-Object { "$_" } | tee %s; exit $LastExitCode'
  opt.shellquote = ""
  opt.shellxquote = ""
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
