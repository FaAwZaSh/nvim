return {
  cmd = { "clangd", "--background-index", "--header-insertion=never" },
  filetypes = { "c", "cpp" },
  root_markers = { "compile_commands.json", ".clangd", ".clang-format", ".git" },
}
