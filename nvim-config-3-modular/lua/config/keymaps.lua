local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")             -- clear search highlight
map("n", "<leader>w", "<cmd>write<CR>")              -- save
map("v", "K", ":m '>+1<CR>gv=gv")   -- move selected lines down
map("v", "J", ":m '<-2<CR>gv=gv")   -- ...and up


-- Navigation: h (left), j (up), k (down), l (right)
local nav = { "n", "v", "o" }
map(nav, "j", "k", { desc = "Move up" })
map(nav, "k", "j", { desc = "Move down" })

-- Split navigation matching h/j/k/l
map("n", "<C-h>", "<C-w>h")   -- left
map("n", "<C-j>", "<C-w>k")   -- up
map("n", "<C-k>", "<C-w>j")   -- down
map("n", "<C-l>", "<C-w>l")   -- right
