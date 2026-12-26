return {
  -- Treesitter (main branch): syntax highlighting + indentation
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local parsers = { "java", "kotlin", "groovy", "xml", "properties", "lua", "vim", "vimdoc" }
      require("nvim-treesitter").install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "java", "kotlin", "groovy", "xml", "jproperties", "lua", "vim", "help" },
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
