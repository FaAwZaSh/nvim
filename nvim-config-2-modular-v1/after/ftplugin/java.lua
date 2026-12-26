-- `java File.java` runs a single-file program directly (JDK 11+).
-- For Maven/Gradle projects use :!mvn exec:java or :!gradle run instead.
vim.keymap.set("n", "<leader>r", function()
  vim.cmd("write"); vim.cmd("!java %")
end, { buffer = true })
