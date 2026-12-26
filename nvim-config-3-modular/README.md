# Neovim config (C/C++, Python, Java, LaTeX) — needs Neovim >= 0.11

Install: copy everything in this folder into ~/.config/nvim/

External tools (one-time):
  Python : npm i -g pyright ; pipx install ruff
  Java   : JDK 17+ and jdtls (brew install jdtls / pacman -S jdtls)
  LaTeX  : TeX Live (latexmk, chktex), texlab, a PDF viewer (zathura/Okular/Skim)
Check with :checkhealth vim.lsp  or  :lsp

Adding a language later:
  1. lsp/<server>.lua            (cmd, filetypes, root_markers, settings)
  2. add it to the table in lua/config/lsp.lua
  3. optional: after/ftplugin/<filetype>.lua for per-language options/keys
