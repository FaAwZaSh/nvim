local buf = vim.api.nvim_get_current_buf()

vim.opt_local.wrap = true            -- prose: wrap long lines...
vim.opt_local.linebreak = true       -- ...at word boundaries
vim.opt_local.breakindent = true
vim.opt_local.spell = true           -- spell check (]s [s z= to navigate/fix)
vim.opt_local.spelllang = "en"
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.conceallevel = 0       -- set to 2 to render \alpha etc. as symbols

-- Move by screen line, since lines are wrapped.
vim.keymap.set("n", "l", "gj", { buffer = buf })
vim.keymap.set("n", "h", "gk", { buffer = buf })

local function build_pdf()
  vim.cmd("write")
  vim.cmd("!cd %:p:h && pdflatex -interaction=nonstopmode -halt-on-error %:t")
end

vim.keymap.set("n", "<leader>lb", build_pdf, { buffer = buf, desc = "LaTeX build" })
vim.keymap.set("n", "<leader>r", build_pdf, { buffer = buf, desc = "LaTeX build" })

vim.keymap.set("n", "<leader>lv", function()
  local pdf = vim.fn.expand("%:p:r") .. ".pdf"
  if vim.fn.filereadable(pdf) == 1 then
    vim.fn.jobstart({ "xdg-open", pdf }, { detach = true })
  else
    vim.notify("PDF not found — run Space+lb first", vim.log.levels.WARN)
  end
end, { buffer = buf, desc = "LaTeX view PDF" })

vim.keymap.set("n", "<leader>lc", function()
  local base = vim.fn.fnameescape(vim.fn.expand("%:p:r"))
  vim.cmd("silent !rm -f " .. base .. ".aux " .. base .. ".log " .. base .. ".out " .. base .. ".toc " .. base .. ".nav " .. base .. ".snm")
  vim.notify("Cleaned LaTeX auxiliary files")
end, { buffer = buf, desc = "LaTeX clean" })
