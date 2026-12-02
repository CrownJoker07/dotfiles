return {
  name = "gradle-kts-lsp",
  description = "Language server for Gradle Kotlin DSL scripts",
  homepage = "https://github.com/WatLon/gradle-kts-lsp",
  licenses = { "Apache-2.0" },
  languages = { "Kotlin" },
  categories = { "LSP" },
  source = {
    id = "pkg:github/WatLon/gradle-kts-lsp@v0.1.1",
    asset = {
      {
        target = "darwin_arm64",
        file = "gradle-kts-lsp-macos-arm64",
        bin = "gradle-kts-lsp-macos-arm64",
      },
      {
        target = "linux_x64",
        file = "gradle-kts-lsp-linux-amd64",
        bin = "gradle-kts-lsp-linux-amd64",
      },
      {
        target = "unix",
        file = "gradle-kts-lsp.jar",
        bin = "java-jar:gradle-kts-lsp.jar",
      },
    },
  },
  bin = {
    ["gradle-kts-lsp"] = "{{source.asset.bin}}",
  },
}
