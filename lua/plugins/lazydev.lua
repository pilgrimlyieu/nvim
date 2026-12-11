return {
  {
    "folke/lazydev.nvim",
    opts = function(_, opts)
      opts.enabled = function(root)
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
