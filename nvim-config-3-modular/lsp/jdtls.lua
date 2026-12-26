return {
  -- jdtls needs a separate data folder per project, so `cmd` is a function.
  cmd = function(dispatchers, config)
    local project = vim.fs.basename(config.root_dir or vim.fn.getcwd())
    local data = vim.fn.stdpath("cache") .. "/jdtls/" .. project
    return vim.lsp.rpc.start({ "jdtls", "-data", data }, dispatchers)
  end,
  filetypes = { "java" },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    if fname == "" then
      on_dir(vim.fn.getcwd())
      return
    end
    local root = vim.fs.root(fname, {
      "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle",
      "mvnw", "gradlew", ".git",
    })
    on_dir(root or vim.fs.dirname(fname))
  end,
}
