vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("GradleKtsCatalogRestart", { clear = true }),
  pattern = "*/gradle/libs.versions.toml",
  callback = function(event)
    local path = vim.api.nvim_buf_get_name(event.buf)
    for _, client in ipairs(vim.lsp.get_clients({ name = "gradle_kts_lsp" })) do
      if client.root_dir and path == vim.fs.joinpath(client.root_dir, "gradle/libs.versions.toml") then
        -- The named :lsp restart command would also restart other Gradle projects.
        client:_restart(client.exit_timeout)
      end
    end
  end,
})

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
