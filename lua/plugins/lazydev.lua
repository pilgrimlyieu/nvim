return {
  {
    "folke/lazydev.nvim",
    opts = function(_, opts)
      opts.enabled = function(root)
        if vim.g.lazydev_enabled ~= nil then
          return vim.g.lazydev_enabled
        end
        return vim.uv.fs_realpath(root) == vim.uv.fs_realpath(vim.fn.stdpath("config"))
      end
      opts.library = opts.library or {}
      vim.list_extend(opts.library, {
        { path = "LuaSnip", words = { "Snip" } },
        { path = "jj.nvim", words = { "jj%." } },
      })
      return opts
    end,
  },
}
