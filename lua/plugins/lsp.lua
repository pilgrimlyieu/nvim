return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      local disabled_markdown_tools = { "markdownlint-cli2", "markdown-toc", "marksman" }

      opts.ensure_installed = opts.ensure_installed or {}
      opts.ensure_installed = vim.tbl_filter(function(name)
        return not vim.tbl_contains(disabled_markdown_tools, name)
      end, opts.ensure_installed)
      if not vim.tbl_contains(opts.ensure_installed, "tinymist") then
        table.insert(opts.ensure_installed, "tinymist")
      end

      opts.npm = vim.tbl_deep_extend("error", opts.npm or {}, {
        install_args = "--min-release-age=0",
      })

      return opts
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = function()
      return { "VeryLazy" }
    end,
    opts = function(_, opts)
      opts.servers = opts.servers or {}

      opts.servers.lua_ls = { enabled = false }
      -- Use lazydev's Lua section; project settings belong in .emmyrc.json.
      opts.servers.emmylua_ls = { settings = { emmylua = vim.NIL } }

      -- The Markdown extra enables marksman by default.  Keep Markdown buffers
      -- quiet: prose notes should not get LSP diagnostics/format hooks unless
      -- this is explicitly re-enabled later.
      opts.servers.marksman = { enabled = false }

      opts.servers.tinymist = vim.tbl_deep_extend("force", opts.servers.tinymist or {}, {
        settings = {
          exportPdf = "never",
          formatterMode = "typstyle",
          semanticTokens = "disable",
        },
      })

      -- Type-checking defaults live in ~/.config/ty/ty.toml.
      opts.servers.ty = vim.tbl_deep_extend("force", opts.servers.ty or {}, {
        settings = {
          ty = {
            -- Ruff already reports syntax errors.
            showSyntaxErrors = false,
          },
        },
      })

      return opts
    end,
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = vim.tbl_deep_extend("force", opts.linters_by_ft or {}, {
        markdown = {},
        ["markdown.mdx"] = {},
      })

      return opts
    end,
  },
}
