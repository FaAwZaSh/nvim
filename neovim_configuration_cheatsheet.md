# Neovim Configuration Cheatsheet

This setup uses **`<Space>`** as both `mapleader` and `maplocalleader`, built on Neovim 0.11+ native APIs (`vim.pack`, `vim.lsp.config`, `vim.lsp.enable`), `blink.cmp`, `fzf-lua`, `nvim-tree`, and the `mini.nvim` suite.

---

## 1. Movement, Editing & Window Management

| Shortcut | Mode | Action | How It Is Implemented |
| :--- | :--- | :--- | :--- |
| **`k`** / **`j`** | Normal, Visual, Op-pending | Move **down** (`k`) or **up** (`j`), wrap-aware | `expr = true, noremap = true` Lua functions checking `vim.v.count == 0` to map `k` $\rightarrow$ `gj`/`j` and `j` $\rightarrow$ `gk`/`k` without recursion. |
| **`<Esc>`** | Normal | Clear search highlights | Maps `<cmd>nohlsearch<CR><Esc>` directly to `<Esc>` so `<leader>c*` mappings (like `<leader>ca`) fire without timeout delay. |
| **`n`** / **`N`** | Normal | Next / previous search match (centered) | Appends `zzzv` to center the screen on the match and unfold lines if needed. |
| **`<C-d>`** / **`<C-u>`** | Normal | Half-page down / up (centered) | Appends `zz` to keep the cursor centered vertically while scrolling. |
| **`<leader>p`** | Visual | Paste without overwriting clipboard | Executes `"_dP`, deleting the highlighted text into the black-hole register (`"_`) before pasting. |
| **`<leader>x`** | Normal, Visual | Delete without yanking | Executes `"_d`, routing deleted text to the black-hole register (`"_`). |
| **`<`** / **`>`** | Visual | Indent left / right and keep selection | Appends `gv` (`<gv` / `>gv`) to reselect the visual block after shifting. |
| **`J`** | Normal | Join lines without moving cursor | Drops mark `z`, joins the line below, and jumps back (`mzJ`z`). |
| **`gcc`** / **`gc`** | Normal (`gcc`), Visual (`gc`) | Toggle line or block comments | `mini.comment` paired with `nvim-ts-context-commentstring` for embedded languages (JSX/Vue/Svelte). |
| **`sa`** / **`sd`** / **`sr`** | Normal, Visual (`sa`) | Add, delete, or replace surrounding quotes/brackets | `mini.surround` (`sa` + motion/selection + char; `sd` + char; `sr` + old + new). |
| **`<A-h/j/k/l>`** | Normal, Visual | Move current line or visual block | Built-in defaults from `mini.move`. |
| **`<C-h/j/k/l>`** | Normal | Move across Neovim splits & tmux panes | `vim-tmux-navigator` commands (`<cmd>TmuxNavigateLeft/Down/Up/Right<CR>`). |
| **`<leader>sv`** / **`sh`** | Normal | Vertical / horizontal window split | Runs `:vsplit<CR>` or `:split<CR>` (respecting `splitright = true` and `splitbelow = true`). |
| **`<C-Arrow>`** | Normal | Resize active split | Adjusts height (`:resize +2/-2`) or width (`:vertical resize -2/+2`). |
| **`<leader>bn`** / **`bp`** | Normal | Next / previous buffer | Cycles open buffers via `:bnext<CR>` and `:bprevious<CR>`. |
| **`<leader>pa`** | Normal | Copy full file path | Expands `%:p`, writes it to the system clipboard register (`+`), and prints the path. |

---

## 2. LSP, Diagnostics & Autocompletion (`blink.cmp` + `efm`)

| Shortcut | Mode | Action | How It Is Implemented |
| :--- | :--- | :--- | :--- |
| **`<Down>`** / **`<C-k>`** / **`<Tab>`** | Insert, `:` Cmdline | Highlight next completion item | `blink.cmp` `select_next` (`<Tab>` falls back to `snippet_forward` in Insert mode). |
| **`<Up>`** / **`<C-j>`** / **`<S-Tab>`** | Insert, `:` Cmdline | Highlight previous completion item | `blink.cmp` `select_prev` (`<S-Tab>` falls back to `snippet_backward` in Insert mode). |
| **`<CR>`** (`<Enter>`) | Insert, `:` Cmdline | Accept selected item (or normal newline/run) | `preselect = false` and `auto_insert = false` keep items unselected initially; once highlighted, `<CR>` triggers `accept`. |
| **`<C-Space>`** | Insert, `:` Cmdline | Toggle completion popup | Explicitly calls `blink.cmp` `{ "show", "hide" }`. |
| **`K`** | Normal | Hover documentation | Calls `vim.lsp.buf.hover` inside rounded floating borders (`vim.o.winborder = "rounded"`). |
| **`<leader>gd`** | Normal | Go to definition (fuzzy picker) | Calls `fzf-lua` `lsp_definitions({ jump_to_single_result = true })`. |
| **`<leader>gD`** | Normal | Go to definition (native) | Calls `vim.lsp.buf.definition` directly. |
| **`<leader>gS`** | Normal | Go to definition in vertical split | Executes `:vsplit` followed by `vim.lsp.buf.definition`. |
| **`<leader>fr`** / **`ft`** / **`fi`** | Normal | Find references, type defs, or implementations | Calls `fzf-lua` `lsp_references`, `lsp_typedefs`, or `lsp_implementations`. |
| **`<leader>fs`** / **`fw`** | Normal | Search document or workspace symbols | Calls `fzf-lua` `lsp_document_symbols` or `lsp_workspace_symbols`. |
| **`<leader>ca`** | Normal | Code actions | Triggers `vim.lsp.buf.code_action`. |
| **`<leader>rn`** | Normal | Rename symbol | Triggers `vim.lsp.buf.rename` across the workspace. |
| **`<leader>oi`** | Normal | Organize imports & format | Applies `source.organizeImports` code action, then schedules `vim.lsp.buf.format` after 50ms via `vim.defer_fn`. |
| **`<leader>d`** / **`<leader>D`** | Normal | Show diagnostic float (cursor / line) | Calls `vim.diagnostic.open_float` with `scope = "cursor"` or `scope = "line"`. |
| **`<leader>nd`** / **`pd`** | Normal | Next / previous diagnostic | Calls `vim.diagnostic.jump({ count = 1 })` or `{ count = -1 }`. |
| **`<leader>ud`** | Normal | Toggle diagnostics on/off | Toggles `vim.diagnostic.enable(not vim.diagnostic.is_enabled())`. |
| **`<leader>q`** | Normal | Open buffer diagnostics in location list | Calls `vim.diagnostic.setloclist({ open = true })`. |

---

## 3. Code Execution, Terminal & Jupyter (`.ipynb`)

| Shortcut | Mode | Action | How It Is Implemented |
| :--- | :--- | :--- | :--- |
| **`<leader>R`** | Normal | Save & run/compile current file | Saves (`:write`), maps `vim.bo.filetype` to a shell command (`python3`/`.venv`, `gcc`, `g++`, `cargo run`, `go run`, `node`, `lua`, `javac`+`java`, `pdflatex`+`xdg-open`), and runs it in `split \| terminal`. |
| **`<leader>t`** | Normal | Toggle floating terminal | Opens an 80% $\times$ 80% centered floating window backed by a persistent hidden buffer (`bufhidden = "hide"`). |
| **`<Esc><Esc>`** | Terminal | Enter Terminal Normal mode | Maps `<C-\><C-n>` to double-`<Esc>` so single `<Esc>` still reaches shell vi-mode. |
| **`<C-q>`** | Terminal | Hide floating terminal | Closes the floating window (`vim.api.nvim_win_close`) while keeping the background shell process alive. |
| **`<leader>mi`** / **`ml`** / **`mv`** / **`mr`** / **`md`** / **`mo`** | Normal, Visual (`mv`) | Jupyter notebook kernel & cell execution | `jupytext.nvim` converts `.ipynb` $\leftrightarrow$ Markdown transparently while `molten-nvim` executes code blocks against a Jupyter kernel. |

---

## 4. Files, Fuzzy Search, Git, Notes & Automation

| Shortcut / Event | Mode / Trigger | Action | How It Is Implemented |
| :--- | :--- | :--- | :--- |
| **`<leader>e`** | Normal | Toggle file explorer sidebar | Calls `require("nvim-tree.api").tree.toggle()` (inside tree: `a` creates files/dirs with `/`, `r` renames, `d` deletes, `x`/`c`/`p` moves/copies). |
| **`<leader>ff`** / **`fg`** / **`fb`** / **`fh`** | Normal | Fuzzy-find files, grep, buffers, or help | Lazy-loads `fzf-lua` on first keypress (`files`, `live_grep`, `buffers`, `help_tags`). |
| **`<leader>fx`** / **`fX`** | Normal | Fuzzy-find document / workspace diagnostics | Calls `fzf-lua` `diagnostics_document` or `diagnostics_workspace`. |
| **`]h`** / **`[h`** | Normal | Jump to next / previous Git hunk | Calls `MiniDiff.goto_hunk("next" / "prev")`. |
| **`<leader>hs`** / **`hp`** / **`hb`** | Normal | Stage hunk, preview diff, or show Git blame | Uses `mini.diff` (`ghgh` operator + `MiniDiff.toggle_overlay()`) and `mini.git` (`show_at_cursor()`). |
| **`<leader>nn`** / **`nf`** / **`ns`** / **`nt`** / **`nw`** | Normal | Obsidian notes (new, find, search, today, workspace) | Lazy-loads `obsidian.nvim` on first Markdown file or keypress, auto-detecting the Notes path from `/etc/os-release`. |
| **Format on Save** | `BufWritePre` | Auto-format code files | Runs `efm` (`stylua`, `ruff`, `prettier_d`, `eslint_d`, `fixjson`, `shfmt`, `clang_format`, `gofumpt`) on real buffers except Markdown. |
| **Project Sessions** | `VimEnter` / `VimLeavePre` | Auto-save & restore project workspace | `mini.sessions` saves/restores buffers and splits per working directory when launching plain `nvim` (`argc() == 0`). |
| **Cursor & Yank Polish** | `BufReadPost` / `TextYankPost` | Restore last cursor position & flash yanked text | Restores the `"` mark on file open and highlights yanked regions via `vim.hl.on_yank()`. |