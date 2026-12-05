return {
  name = "kmp_lsp",
  config = {
    cmd = { "kmp-lsp" },
    filetypes = { "swift" },
    root_markers = {
      { "settings.gradle", "settings.gradle.kts", "Package.swift" },
      ".git",
    },
  },
}
