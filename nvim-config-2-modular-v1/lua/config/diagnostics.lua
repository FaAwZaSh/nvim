-- How errors / warnings are displayed.
vim.diagnostic.config({
  virtual_text = { prefix = "●", spacing = 2 },
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = "E", [vim.diagnostic.severity.WARN] = "W",
    [vim.diagnostic.severity.INFO] = "I",  [vim.diagnostic.severity.HINT] = "H",
  } },
  underline = true,
  update_in_insert = false,       -- don't nag while you're mid-word
  severity_sort = true,
  float = { border = "rounded", source = true },
})

-- Toggle between short end-of-line text and full messages on their own line.
local full_lines = false
vim.keymap.set("n", "<leader>dl", function()
  full_lines = not full_lines
  vim.diagnostic.config({ virtual_lines = full_lines, virtual_text = not full_lines })
end, { desc = "Toggle full diagnostic lines" })
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>dq", vim.diagnostic.setqflist)   -- all errors -> quickfix
-- built in: ]d and [d jump to next/previous error.
