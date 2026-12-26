return {
  -- Mason: installs language servers into ~/.local/share/nvim/mason
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    config = true,
  },

  -- LSP: Java (jdtls) and Kotlin (JetBrains kotlin-lsp)
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig", -- provides the server configs used by vim.lsp.enable
      "saghen/blink.cmp",
    },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("jdtls", {
        settings = {
          java = {
            signatureHelp = { enabled = true },
            contentProvider = { preferred = "fernflower" }, -- decompile classes on goto-definition
            saveActions = { organizeImports = true },
          },
        },
      })

      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = { "jdtls", "kotlin_lsp" },
        automatic_enable = true,
      })

      -- Built-in defaults already cover: K, grn (rename), gra (code action),
      -- grr (references), gri (implementation), gO (symbols), [d / ]d
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "LSP: Go to Definition")
          map("gD", vim.lsp.buf.declaration, "LSP: Go to Declaration")
          map("<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "LSP: Format Buffer")
          map("<leader>ld", vim.diagnostic.open_float, "LSP: Line Diagnostics")
        end,
      })

      vim.diagnostic.config({
        virtual_text = true,
        severity_sort = true,
        float = { border = "rounded" },
      })
    end,
  },

  -- Completion
  {
    "saghen/blink.cmp",
    version = "1.*", -- use release tags so the prebuilt fuzzy-matcher binary is downloaded
    event = "InsertEnter",
    opts = {
      keymap = { preset = "default" }, -- <C-y> accept, <C-n>/<C-p> navigate, <C-space> open
      completion = { documentation = { auto_show = true } },
      signature = { enabled = true },
      sources = { default = { "lsp", "path", "buffer" } },
    },
  },
}
