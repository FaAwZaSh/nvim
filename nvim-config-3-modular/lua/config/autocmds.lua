-- Code that runs when something happens.

-- Format on save, only for these filetypes (LaTeX is left alone on purpose).
local format_on_save = { c = true, cpp = true, python = true, java = true }
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(ev)
    if not format_on_save[vim.bo[ev.buf].filetype] then return end
    local clients = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" })
    if #clients > 0 then vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 2000 }) end
  end,
})

-- Flash the text you just yanked.
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() (vim.hl or vim.highlight).on_yank({ timeout = 150 }) end,
})

-- Reopen files where you left off.
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if vim.fn.filereadable(name) == 0 then return end   -- skip directories/netrw
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
