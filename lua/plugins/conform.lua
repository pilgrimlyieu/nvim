return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    for _, ft in ipairs({
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "json",
      "jsonc",
      "json5",
      "vue",
      "css",
      "scss",
      "less",
      "html",
      "graphql",
      "yaml",
      "svelte",
      "astro",
      "handlebars",
    }) do
      opts.formatters_by_ft[ft] = { "oxfmt" }
    end

    local oxfmt_cwd = require("conform.formatters.oxfmt").cwd
    opts.formatters.oxfmt = {
      cwd = function(self, ctx)
        return oxfmt_cwd(self, ctx) or ctx.dirname
      end,
    }
    -- Override the Markdown extra's formatters and TOC rewriting.
    opts.formatters_by_ft.markdown = {}
    opts.formatters_by_ft["markdown.mdx"] = {}
  end,
}
