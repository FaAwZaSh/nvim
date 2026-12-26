-- Editor options.
local o = vim.opt

o.number = true                -- absolute number on the current line...
o.relativenumber = true        -- ...relative numbers everywhere else
o.cursorline = true
o.signcolumn = "yes"           -- always show the gutter so text doesn't jump
o.termguicolors = true
o.scrolloff = 8
o.wrap = false
o.showmode = false             -- the statusline already shows the mode

o.tabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.smartindent = true

o.ignorecase = true
o.smartcase = true

o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.mouse = "a"

-- Completion popup: always show it, even for one match; don't pre-select.
o.completeopt = { "menu", "menuone", "noselect", "popup" }

vim.g.tex_flavor = "latex"     -- treat every .tex file as LaTeX (not plain TeX)
o.clipboard = "unnamedplus"
-- netrw does many internal yanks/deletes; keep those off the system clipboard
-- so no clipboard helper (xclip/wl-copy) is spawned on every listing redraw.
vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
  callback = function()
    vim.o.clipboard = (vim.bo.filetype == "netrw") and "" or "unnamedplus"
  end,
})
-- Python's built-in indent uses 2 levels inside brackets and aligns the
-- closing bracket with the last line. Use one level, and align with the opener.
vim.g.python_indent = {
  open_paren = "shiftwidth()",
  nested_paren = "shiftwidth()",
  continue = "shiftwidth()",
  closed_paren_align_last_line = false,
}
