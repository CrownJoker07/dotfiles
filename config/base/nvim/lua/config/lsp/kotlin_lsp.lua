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
