return {
  {
    "folke/lazydev.nvim",
    opts_extend = { "library" },
    opts = {
      enabled = function(root)
        if vim.g.lazydev_enabled ~= nil then
          return vim.g.lazydev_enabled
        end
        return vim.uv.fs_realpath(root) == vim.uv.fs_realpath(vim.fn.stdpath("config"))
      end,
      library = {
        { path = "LuaSnip", words = { "Snip" } },
        { path = "jj.nvim", words = { "jj%." } },
      },
    },
  },
}
