return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      local excluded = { "markdownlint-cli2", "markdown-toc", "marksman" }
      opts.ensure_installed = vim.tbl_filter(function(name)
        return not vim.tbl_contains(excluded, name)
      end, opts.ensure_installed or {})
      if not vim.tbl_contains(opts.ensure_installed, "oxfmt") then
        table.insert(opts.ensure_installed, "oxfmt")
      end

      opts.npm = { install_args = { "--min-release-age=0" } }
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = function()
      return { "VeryLazy" }
    end,
    opts = function(_, opts)
      opts.servers.lua_ls = { enabled = false }
      -- Use lazydev's Lua section; project settings belong in .emmyrc.json.
      opts.servers.emmylua_ls = { settings = { emmylua = vim.NIL } }

      -- The Markdown extra enables marksman; prose notes stay quiet.
      opts.servers.marksman = { enabled = false }

      opts.servers.cssls = {}
      opts.servers.just = {}
      opts.servers.oxlint = {}
      opts.servers.oxfmt = { enabled = false }

      -- The upstream .git fallback starts Tailwind even in unrelated projects.
      -- Config files or dependencies also cover Tailwind v4's CSS-first setup.
      opts.servers.tailwindcss.root_dir = function(bufnr, on_dir)
        local markers = {
          "tailwind.config.js",
          "tailwind.config.cjs",
          "tailwind.config.mjs",
          "tailwind.config.ts",
        }
        local util = require("lspconfig.util")
        local name = vim.api.nvim_buf_get_name(bufnr)
        markers = util.insert_package_json(markers, "tailwindcss", name)
        local root = vim.fs.root(bufnr, markers)
        if root then
          on_dir(root)
        end
      end

      opts.servers.taplo = { enabled = false }
      opts.servers.tombi = {}

      opts.servers.tinymist.settings.exportPdf = "never"
      opts.servers.tinymist.settings.semanticTokens = "disable"

      -- Type-checking defaults live in ~/.config/ty/ty.toml.
      opts.servers.ty.settings = { ty = { showSyntaxErrors = false } }
    end,
  },
  {
    "SmiteshP/nvim-navic",
    optional = true,
    opts = function()
      -- https://github.com/SmiteshP/nvim-navic/pull/175
      -- Async attachment must request symbols for its buffer, not the current file.
      local lib = require("nvim-navic.lib")
      local request = lib.request_symbol
      lib.request_symbol = function(bufnr, handler, client, uri, retries)
        if vim.api.nvim_buf_is_loaded(bufnr) then
          return vim.api.nvim_buf_call(bufnr, function()
            return request(bufnr, handler, client, uri, retries)
          end)
        end
      end
    end,
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft.markdown = {}
      opts.linters_by_ft["markdown.mdx"] = {}
    end,
  },
}
