-- File explorer (netrw ships with Neovim), find, and grep.
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 0 
vim.g.netrw_winsize = 25
vim.keymap.set("n", "<leader>e", "<cmd>Lexplore<CR>")

local o = vim.opt
o.path:append("**")               -- :find searches every subfolder
o.wildignore:append({ "*.o", "*.out", "*.class", "*.pyc", "*/__pycache__/*",
                      "*.aux", "*.log", "*.toc", "*.synctex.gz", "*.fls",
                      "*.fdb_latexmk", "*/.git/*", "*/build/*" })
vim.keymap.set("n", "<leader>ff", ":find ")
vim.keymap.set("n", "<leader>fb", ":ls<CR>:b<Space>")

if vim.fn.executable("rg") == 1 then
  o.grepprg = "rg --vimgrep --smart-case"
  o.grepformat = "%f:%l:%c:%m"
end
vim.keymap.set("n", "<leader>fg", ":silent grep ")
vim.api.nvim_create_autocmd("QuickFixCmdPost", { pattern = "grep", command = "copen" })

local files
vim.api.nvim_create_autocmd("CmdlineEnter", {
  pattern = ":", callback = function() files = nil end,   -- rescan next time
})


