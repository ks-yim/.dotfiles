require("kotlin").setup_kotlin_lsp({
  root_markers = {
    "gradlew",
    ".git",
    "mvnw",
  },
  jvm_args = {
    "-Xmx4g",
  },
})
