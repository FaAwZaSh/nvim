vim.opt_local.conceallevel = 2       -- hide **, `, link syntax, etc.
vim.opt_local.concealcursor = "nc"   -- keep it hidden on the cursor line in normal mode
pcall(vim.treesitter.start)          -- colored headings, code, links (parser is bundled)
