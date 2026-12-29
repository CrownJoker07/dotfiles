local tools = {
  "bash-language-server",
  "clangd",
  "kmp-lsp",
  "kotlin-lsp",
  "prettier",
  "pyright",
  "roslyn-language-server",
  "rust-analyzer",
  "shfmt",
  "stylua",
  "tree-sitter-cli",
  "typescript-language-server",
  "vue-language-server",
}

return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "mason-org/mason.nvim",
    },
    opts = function()
      return {
        -- Avoid automatic installs in headless checks; manual commands still work.
        run_on_start = #vim.api.nvim_list_uis() > 0,
        start_delay = 3000,
        ensure_installed = tools,
        integrations = {
          ["mason-lspconfig"] = false,
          ["mason-null-ls"] = false,
          ["mason-nvim-dap"] = false,
        },
      }
    end,
  },
}
