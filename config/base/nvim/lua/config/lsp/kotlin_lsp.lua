vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("config_kotlin_jar_sources", { clear = true }),
  pattern = "jar://*!/*",
  desc = "Read Kotlin LSP sources from JAR archives",
  callback = function(event)
    local archive, entry = event.match:match("^jar://(.+)!/(.+)$")
    entry = vim.uri_decode(entry)
    local options = vim.bo[event.buf]
    if vim.endswith(entry, ".class") or vim.endswith(entry, ".kotlin_builtins") then
      local client = vim.lsp.get_clients({ name = "kotlin_lsp" })[1]
      local response = client and client:request_sync("workspace/executeCommand", {
        command = "decompile",
        arguments = { vim.uri_from_bufnr(event.buf) },
      }, 5000, event.buf)
      local result = response and response.result
      if type(result) ~= "table" or type(result.code) ~= "string" then
        local reason = response and response.err and response.err.message
        vim.notify(reason or "Kotlin LSP could not load " .. entry, vim.log.levels.WARN)
        return
      end

      vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, vim.split(result.code, "\n", { plain = true }))
      options.buftype = "nowrite"
      options.swapfile = false
      options.modified = false
      options.modifiable = false
      options.filetype = result.language and result.language:lower() or "java"
    else
      vim.fn["zip#Read"]("zipfile://" .. vim.uri_decode(archive) .. "::" .. entry, 1)
    end
    options.readonly = true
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
