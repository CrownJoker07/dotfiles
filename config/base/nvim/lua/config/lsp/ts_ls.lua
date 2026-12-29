return {
  name = "ts_ls",
  config = {
    cmd = {
      "typescript-language-server",
      "--stdio",
    },
    init_options = {
      maxTsServerMemory = 12288,
      plugins = {
        {
          name = "@vue/typescript-plugin",
          location = vim.fs.joinpath(
            vim.fn.stdpath("data"),
            "mason/packages/vue-language-server/node_modules/@vue/language-server"
          ),
          languages = { "vue" },
        },
      },
    },
    filetypes = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "vue",
    },
    root_markers = {
      "tsconfig.json",
      "jsconfig.json",
      "package.json",
      ".git",
    },
  },
}
