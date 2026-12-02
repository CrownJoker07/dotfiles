return {
  name = "gradle_kts_lsp",
  config = {
    cmd = { "gradle-kts-lsp" },
    filetypes = { "kotlin" },
    root_dir = function(bufnr, on_dir)
      if vim.api.nvim_buf_get_name(bufnr):match("%.gradle%.kts$") then
        local root = vim.fs.root(bufnr, { "settings.gradle.kts", "settings.gradle" })
        if root then
          on_dir(root)
        end
      end
    end,
    workspace_required = true,
  },
}
