local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")             -- clear search highlight
map("n", "<leader>w", "<cmd>write<CR>")              -- save
map("v", "J", ":m '>+1<CR>gv=gv")                    -- move selected lines down
map("v", "K", ":m '<-2<CR>gv=gv")                    -- ...and up

-- Navigation: j (left), l (down), h (up), k (right)
local nav = { "n", "v", "o" }
map(nav, "j", "h", { desc = "Move left" })
map(nav, "l", "j", { desc = "Move down" })
map(nav, "h", "k", { desc = "Move up" })
map(nav, "k", "l", { desc = "Move right" })

-- Split navigation matching j/l/h/k
map("n", "<C-j>", "<C-w>h")
map("n", "<C-l>", "<C-w>j")
map("n", "<C-h>", "<C-w>k")
map("n", "<C-k>", "<C-w>l")
