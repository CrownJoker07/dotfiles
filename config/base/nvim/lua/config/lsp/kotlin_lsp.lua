vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("config_kotlin_jar_sources", { clear = true }),
  pattern = "jar://*!/*",
  desc = "Read Kotlin LSP sources from JAR archives",
  callback = function(event)
    local archive, entry = event.match:match("^jar://(.+)!/(.+)$")
    vim.fn["zip#Read"]("zipfile://" .. vim.uri_decode(archive) .. "::" .. vim.uri_decode(entry), 1)
    vim.bo[event.buf].readonly = true
  end,
})

return {
  name = "kotlin_lsp",
  config = {
    cmd = { "intellij-server", "--stdio" },
    filetypes = { "kotlin" },
    root_markers = {
      "settings.gradle",
      "settings.gradle.kts",
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
      "workspace.json",
    },
    workspace_required = true,
  },
}
