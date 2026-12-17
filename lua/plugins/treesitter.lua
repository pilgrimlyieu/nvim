return {
  {
    "tree-sitter-grammars/tree-sitter-markdown",
    name = "tree-sitter-markdown-with-admonitions",
    commit = "a0a00f817d02412bd92c54d316f164d827b57b5c",
    lazy = false,
    priority = 1000,
    build = function(plugin)
      require("config.markdown_parser").build(plugin)
    end,
    config = function(plugin)
      -- Load before any Markdown query/parser; :TSUpdate can keep managing
      -- its stock parsers without replacing this library.
      require("config.markdown_parser").setup(plugin)
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      local ts_util = require("lazyvim.util.treesitter")
      -- The maintained Typst parser is loaded outside the stock install directory.
      local get_installed = ts_util.get_installed
      function ts_util.get_installed(update)
        local installed = get_installed(update)
        installed.typst = true
        return installed
      end

      -- LazyVim's have_query() compiles the full query at FileType time,
      -- before the first frame (~150ms for cpp highlights). An existence
      -- check is enough here; the query is compiled when highlighting
      -- actually starts (deferred to after UIEnter, see config.options).
      function ts_util.have_query(lang, query)
        local key = lang .. ":" .. query
        if ts_util._queries[key] == nil then
          ts_util._queries[key] = #vim.treesitter.query.get_files(lang, query) > 0
        end
        return ts_util._queries[key]
      end

      opts.ensure_installed = vim.tbl_filter(function(parser)
        return parser ~= "typst"
      end, opts.ensure_installed or {})
      for _, parser in ipairs({
        "html",
        "markdown",
        "markdown_inline",
        "vue",
        "css",
        "scss",
      }) do
        if not vim.tbl_contains(opts.ensure_installed, parser) then
          table.insert(opts.ensure_installed, parser)
        end
      end
    end,
  },
  {
    "windwp/nvim-ts-autotag",
    opts = {
      per_filetype = {
        markdown = {
          enable_close = false,
          enable_rename = false,
          enable_close_on_slash = false,
        },
      },
    },
  },
}
