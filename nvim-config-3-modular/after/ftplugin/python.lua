vim.keymap.set("n", "<leader>r", function()
  vim.cmd("write"); vim.cmd("!python3 %")
end, { buffer = true })
