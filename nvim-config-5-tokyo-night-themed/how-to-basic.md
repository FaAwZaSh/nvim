# Neovim Beginner & Workflow Guide (`how-to-basic`)

This guide is built directly from your [`init.lua`](file:///home/faawzash/.config/nvim/current/init.lua) configuration. It starts from the basics so you can get productive quickly—even if you are new to Neovim—and covers general movement, writing and parsing code (**C, C++, Python, LaTeX**, and more), running and troubleshooting code, DevOps & Git workflows, fuzzy finding, window/directory traversal, and floating terminals.

---

## Table of Contents

1. [How to Read This Guide](#1-how-to-read-this-guide)
2. [Neovim Basics in 2 Minutes](#2-neovim-basics-in-2-minutes)
3. [General Movement & Editing Quirks](#3-general-movement--editing-quirks)
4. [Windows, Buffers & Directory Traversal](#4-windows-buffers--directory-traversal)
5. [Fuzzy Finding Everything (`fzf-lua`)](#5-fuzzy-finding-everything-fzf-lua)
6. [Opening Terminals & Running Code](#6-opening-terminals--running-code)
7. [Writing, Parsing & Troubleshooting Code (C, C++, Python, LaTeX)](#7-writing-parsing--troubleshooting-code-c-c-python-latex)
8. [DevOps & Git Workflows](#8-devops--git-workflows)
9. [Other Built-in Features (Jupyter/Molten, Obsidian, Sessions, PDFs)](#9-other-built-in-features-jupytermolten-obsidian-sessions-pdfs)
10. [Quick-Reference Cheat Sheet (`init.lua` Custom Keymaps)](#10-quick-reference-cheat-sheet-initlua-custom-keymaps)

---

## 1. How to Read This Guide

### Key Notation

| Notation | Meaning |
| :--- | :--- |
| `<leader>` | Your **Spacebar** (`" "`). Press `Space`, release it, then press the next key(s). |
| `<C-x>` | Hold **Ctrl** and press `x` (e.g., `<C-d>` = `Ctrl+d`). |
| `<M-x>` | Hold **Alt** (Meta) and press `x`. |
| `<CR>` | **Enter** / Return key. |
| `<Esc>` | **Escape** key. |
| `<S-Tab>` | **Shift + Tab**. |

### Custom vs. Built-in Labels

Because `init.lua` combines your own custom mappings with core Vim commands and plugin defaults, items in this guide are tagged so you know where they come from:

- **`[Custom]`** — Explicitly defined in your `init.lua`.
- **`[Core Vim]`** — Built into Neovim/Vim by default.
- **`[Plugin Default]`** — Provided automatically by an installed plugin (like `nvim-tree`, `fzf-lua`, or `mini.nvim`).

> [!TIP]
> **Built-in Key Hint Popup (`mini.clue`)**: If you forget a `<leader>` keybinding, press `Space` (`<leader>`) and **wait a moment**. A popup window will appear listing the available next keys. The same hint popup triggers when you press `g`, `[`, or `]` in Normal mode.

---

## 2. Neovim Basics in 2 Minutes

Neovim is **modal**—the same key does different things depending on which mode you are in. Look at the left side of your bottom statusbar (`lualine`) to see your current mode.

| Mode | What it's for | How to enter | How to leave |
| :--- | :--- | :--- | :--- |
| **Normal** | Moving around, running commands, deleting/copying | Default mode on startup | — |
| **Insert** | Typing text/code like a normal editor | `i` (before cursor), `a` (after cursor), `o` (new line below) | `<Esc>` |
| **Visual** | Selecting text (`v` chars, `V` whole lines, `<C-v>` block) | `v`, `V`, or `<C-v>` from Normal mode | `<Esc>` |
| **Command** | Saving, quitting, running `:Commands` | `:` from Normal mode | `<Esc>` or `<CR>` |
| **Terminal** | Typing directly into a shell inside Neovim | `<leader>t` or `<leader>R` | `<Esc><Esc>` `[Custom]` |

### Saving, Quitting, and Undoing `[Core Vim]`

Run these from **Normal mode** (press `<Esc>` first if you are unsure):

1. **Save file:** Type `:w` and press `<CR>`.
2. **Quit current window:** Type `:q` and press `<CR>`.
3. **Save and quit:** Type `:wq` and press `<CR>`.
4. **Quit without saving:** Type `:q!` and press `<CR>`.
5. **Undo / Redo:** Press `u` to undo, `<C-r>` to redo. (Your `init.lua` enables `undofile`, so undo history is saved across restarts.)

---

## 3. General Movement & Editing Quirks

### ⚠️ Important: Your `j` and `k` Keys Are Inverted `[Custom]`

In standard Vim, `j` moves down and `k` moves up. **Your `init.lua` explicitly flips them** and makes them wrap-aware (so moving across wrapped lines in Markdown/text works visually):

| Key | Direction | Behavior `[Custom]` |
| :--- | :--- | :--- |
| **`h`** | Left | Move cursor left `[Core Vim]` |
| **`k`** | **Down** | Moves **down** (visual line when wrapped, or `count` lines if given a number) `[Custom]` |
| **`j`** | **Up** | Moves **up** (visual line when wrapped, or `count` lines if given a number) `[Custom]` |
| **`l`** | Right | Move cursor right `[Core Vim]` |

> [!NOTE]
> **Watch out for Ctrl combinations!** While bare `j`/`k` are inverted (and `blink.cmp` completion uses `<C-k>` next / `<C-j>` prev), **`vim-tmux-navigator` uses standard directions**: `<C-j>` moves to the window **below** and `<C-k>` moves to the window **above**.

### Essential Text & File Navigation `[Core Vim]`

| Key | Action |
| :--- | :--- |
| `w` / `b` / `e` | Jump forward to next word / back to previous word / to end of word |
| `0` / `^` / `$` | Jump to start of line / first non-blank character / end of line |
| `gg` / `G` | Jump to top of file / bottom of file (or `<line>G` to jump to a line number) |
| `%` | Jump between matching brackets `()`, `{}`, `[]` |
| `/text<CR>` | Search forward for `text` (case-insensitive unless uppercase is used) |
| `?text<CR>` | Search backward for `text` |
| `*` | Search forward for the word under the cursor |

### Centered Scrolling, Search & Clipboard `[Custom]`

| Key | Mode | Action |
| :--- | :--- | :--- |
| `n` / `N` | Normal | Next / previous search match, centered on screen (`nzzzv` / `Nzzzv`) |
| `<Esc>` | Normal | Clear search highlights (`:nohlsearch`) |
| `<C-d>` / `<C-u>` | Normal | Scroll half-page down / up, centered on screen |
| `J` | Normal | Join current line with the one below while keeping cursor in place |
| `<leader>p` | Visual | Paste over selected text **without overwriting** your clipboard/yank register |
| `<leader>x` | Normal / Visual | Delete text **without copying** it to your clipboard |
| `<` / `>` | Visual | Indent left / right and keep the visual selection active |
| `<leader>pa` | Normal | Copy the current file's full path to the system clipboard and print it |

> [!TIP]
> **System Clipboard & Cursor Restore**: `init.lua` sets `clipboard = "unnamedplus"`, so normal `y` (yank), `d` (delete), and `p` (paste) automatically share your OS clipboard. Reopening a file also restores your cursor to the last edited line, and yanking briefly highlights the copied text.

---

## 4. Windows, Buffers & Directory Traversal

Understanding Neovim's three layers makes multi-file work easy:
- **Buffer:** A file loaded into memory (even if not currently visible).
- **Window (Split):** A viewport showing a buffer.
- **File Explorer (`nvim-tree`):** A sidebar tree for browsing and editing files/directories on disk.

### Opening, Closing, Moving & Resizing Windows

| Key | Action | Source |
| :--- | :--- | :--- |
| `<leader>sv` | Split current window **vertically** (new pane opens to the right) | `[Custom]` |
| `<leader>sh` | Split current window **horizontally** (new pane opens below) | `[Custom]` |
| `<leader>wc` | **Close** the current window (keeps buffer in memory) | `[Custom]` |
| `<leader>wo` | Close **all other** windows, keeping only the current one | `[Custom]` |
| `<C-h>` / `<C-l>` | Move to left / right window (also crosses seamlessly into **tmux** panes) | `[Custom]` |
| `<C-j>` / `<C-k>` | Move to **bottom** / **top** window (also crosses into **tmux** panes) | `[Custom]` |
| `<C-Up>` / `<C-Down>` | Increase / decrease window height by 2 rows | `[Custom]` |
| `<C-Left>` / `<C-Right>` | Decrease / increase window width by 2 columns | `[Custom]` |

### Switching & Closing Buffers

| Key / Command | Action | Source |
| :--- | :--- | :--- |
| `<leader>bn` | Switch to **next** open buffer | `[Custom]` |
| `<leader>bp` | Switch to **previous** open buffer | `[Custom]` |
| `<leader>bd` | **Delete** (close) current buffer **without breaking your split layout** (`mini.bufremove`) | `[Custom]` |
| `<leader>fb` | Fuzzy-search and switch among open buffers (`fzf-lua`) | `[Custom]` |
| `:ls` | List all open buffers in the command area | `[Core Vim]` |

### Directory Traversal with `nvim-tree`

Press **`<leader>e`** `[Custom]` from anywhere to open or close the file explorer sidebar (width 35, hidden dotfiles shown by default).

Inside the `nvim-tree` sidebar:

| Key | Action | Source |
| :--- | :--- | :--- |
| `<CR>` or `o` | Expand/collapse folder, open file, or **open `.pdf` in external system viewer** | `[Custom]` |
| `<C-v>` / `<C-x>` | Open file in a vertical / horizontal split | `[Plugin Default]` |
| `a` | **Create** a new file (end with `/` to create a directory, e.g., `src/utils/`) | `[Plugin Default]` |
| `r` | **Rename** file or directory | `[Plugin Default]` |
| `d` | **Delete** file or directory (asks confirmation) | `[Plugin Default]` |
| `x` / `c` / `p` | **Cut** / **Copy** / **Paste** file or directory | `[Plugin Default]` |
| `-` | Navigate up to parent directory | `[Plugin Default]` |
| `R` | Refresh the tree | `[Plugin Default]` |
| `H` | Toggle hiding dotfiles | `[Plugin Default]` |
| `g?` | Show all `nvim-tree` keybindings in a popup | `[Plugin Default]` |

### Automatic Project Sessions (`mini.sessions`)

- If you launch `nvim` inside a project folder **with no file arguments**, `init.lua` automatically restores your previous open buffers, current directory, folds, tabs, and window sizes for that folder.
- When you exit (`:qa` or `:wq` on the last window), it automatically closes `nvim-tree` and saves the session—as long as at least one real file buffer was open.

---

## 5. Fuzzy Finding Everything (`fzf-lua`)

Fuzzy finding lets you jump to files, text, errors, or symbols in seconds without browsing folders manually.

### Search Pickers `[Custom]`

| Key | Picker | What it finds |
| :--- | :--- | :--- |
| `<leader>ff` | **Files** | Any file in the current project directory |
| `<leader>fg` | **Live Grep** | Search text/code/regex across all files in the project |
| `<leader>fb` | **Buffers** | Currently open files in memory |
| `<leader>fh` | **Help Tags** | Neovim & plugin documentation |
| `<leader>fx` | **Document Diagnostics** | Errors/warnings in the current file |
| `<leader>fX` | **Workspace Diagnostics** | Errors/warnings across the whole workspace |

### Code-Aware LSP Fuzzy Pickers `[Custom]`

(Available whenever a language server is attached to the file)

| Key | Picker | What it finds |
| :--- | :--- | :--- |
| `<leader>gd` | **Definitions** | Jump to where symbol is defined (jumps immediately if only 1 result) |
| `<leader>fr` | **References** | Every place the symbol under cursor is used |
| `<leader>ft` | **Type Definitions** | Jump to the type/struct/class definition |
| `<leader>fs` | **Document Symbols** | Functions, classes, variables, and headings in the current file |
| `<leader>fw` | **Workspace Symbols** | Functions/classes/types across the entire project |
| `<leader>fi` | **Implementations** | Implementations of an interface/trait/abstract method |

### Useful Keys Inside Any `fzf-lua` Window `[Plugin Default]`

| Key | Action |
| :--- | :--- |
| Type text | Filter results live (space-separated tokens match in any order) |
| `<C-n>` / `<C-p>` or `<Down>` / `<Up>` | Move down / up through results |
| `<CR>` | Open selected item in current window |
| `<C-v>` / `<C-x>` | Open selected item in a vertical / horizontal split |
| `<Tab>` | Mark/unmark multiple items |
| `<C-q>` | Send selected (or all) results to Neovim's quickfix list for batch editing |
| `<Esc>` | Close the finder without opening anything |

---

## 6. Opening Terminals & Running Code

### Floating Terminal (`<leader>t`) `[Custom]`

Your `init.lua` includes a centered 80%-size floating terminal with a persistent shell session:

1. **Open / Toggle:** Press **`<leader>t`** in Normal mode. It opens in Terminal mode ready for typing.
2. **Switch to Terminal Normal mode (to scroll/copy output):** Press **`<Esc><Esc>`** (double Escape).
   - *Why double Escape?* Single `<Esc>` passes straight through to your shell (so `zsh-vi-mode` or terminal apps like `fzf`/`vim` work normally).
   - Once in Terminal Normal mode, you can scroll with your movement keys (`k`/`j`, `<C-u>`/`<C-d>`) and copy text with `y`. Press `i` or `a` to resume typing in the shell.
3. **Hide the floating terminal without killing your running shell:** Press **`<C-q>`** in Terminal mode, or **`<leader>t`** in Normal mode. Moving focus to another window (`BufLeave`) also hides it automatically.
4. **Exit permanently:** Type `exit` in the shell (when a terminal exits with status `0`, its buffer is automatically cleaned up).

### Save & Run Current File (`<leader>R`) `[Custom]`

Press **`<leader>R`** in Normal mode to save the file (`:write`) and run it inside a **bottom horizontal split terminal** (which pauses with `Press Enter to close...` on Linux or `pause` on Windows so you can read output/errors):

| Language (`filetype`) | Command executed by `<leader>R` |
| :--- | :--- |
| **Python** (`python`) | `python3 <file>` (or `python <file>` on Windows) |
| **C** (`c`) | `gcc <file> -o <out> && <out>` |
| **C++** (`cpp`) | `g++ <file> -o <out> && <out>` |
| **LaTeX** (`tex` / `plaintex`) | Creates `<file_dir>/build/`, runs `pdflatex -interaction=nonstopmode -halt-on-error -output-directory=<build> <file>`, moves `<stem>.pdf` next to your `.tex` file, and opens it with `xdg-open` (or `start` on Windows) |
| **Rust** (`rust`) | `cargo run` |
| **Go** (`go`) | `go run <file>` |
| **JavaScript** (`javascript`) | `node <file>` |
| **Lua** (`lua`) | `lua <file>` |
| **Java** (`java`) | `javac <file> && java -cp <dir> <ClassName>` |

> [!TIP]
> **Interactive Programs & Build Flags**: Because `<leader>R` opens an interactive terminal split and switches to Insert mode, programs that read from `stdin` (like Python `input()`, C `scanf`, or C++ `std::cin`) work right away. For multi-file C/C++ projects or custom compiler flags (`-O2`, `-Wall`, CMake, `pytest`), press `<leader>t` to run commands in your persistent floating terminal.

---

## 7. Writing, Parsing & Troubleshooting Code (C, C++, Python, LaTeX)

### Autocompletion & Function Signatures (`blink.cmp`) `[Custom]`

As you type code (and even on the `:` command line), `blink.cmp` pulls suggestions from your **LSP**, **file paths**, **open buffer words**, and **snippets**. Signature parameter hints appear automatically as you type function arguments.

*(Note: Completion menu auto-popup is turned off in Markdown files so prose writing isn't interrupted; press `<C-Space>` if you want it manually.)*

| Key | Action (in Insert / Command mode) |
| :--- | :--- |
| `<C-Space>` | Manually open or hide the completion menu |
| `<C-k>` or `<Down>` or `<Tab>` | Highlight **next** completion item (or jump to next snippet placeholder with `<Tab>`) |
| `<C-j>` or `<Up>` or `<S-Tab>` | Highlight **previous** completion item (or jump to previous snippet placeholder with `<S-Tab>`) |
| `<CR>` | Accept the highlighted suggestion (or insert a normal newline if nothing is selected) |

### Code Navigation, Inspection & Refactoring (LSP) `[Custom]`

| Key | Action |
| :--- | :--- |
| `K` | Show hover documentation / type signature under cursor |
| `<leader>gd` | Go to definition via `fzf-lua` (auto-jumps if there is a single match) |
| `<leader>gD` | Go to definition directly via native LSP |
| `<leader>gS` | Open a **vertical split** and jump to definition there |
| `<leader>ca` | Open **Code Actions** (quick fixes, auto-imports, refactors) |
| `<leader>rn` | **Rename** symbol safely across all files in the project |
| `<leader>oi` | **Organize imports** and format the file |
| `<leader>fr` / `<leader>fs` / `<leader>fw` | Fuzzy-find references / file symbols / workspace symbols |

### Debugging & Troubleshooting Code

> [!IMPORTANT]
> **No Step-Through Debugger Plugin Installed:** Your `init.lua` does **not** include a DAP debugger (like `nvim-dap` for breakpoints/stepping). Instead, your workflow relies on **real-time compiler/linter diagnostics**, **hover/definition checks**, and **running tests/binaries** in `<leader>R`, `<leader>t`, or Molten (`<leader>m*`).

Use these keybindings to find and fix bugs fast:

| Key | Action | Source |
| :--- | :--- | :--- |
| `<leader>d` | Open floating diagnostic popup for the error/warning **under cursor** | `[Custom]` |
| `<leader>D` | Open floating diagnostic popup for **all errors on the current line** | `[Custom]` |
| `<leader>nd` / `<leader>pd` | Jump to **next** / **previous** diagnostic in the file | `[Custom]` |
| `<leader>q` | Open the location list (`loclist`) showing all diagnostics in the file | `[Custom]` |
| `<leader>fx` / `<leader>fX` | Fuzzy-search diagnostics in current file / entire workspace | `[Custom]` |
| `<leader>ud` | Toggle diagnostics on/off temporarily | `[Custom]` |

#### Typical Debugging Loop for C / C++ / Python / LaTeX:
1. Check inline diagnostics (`●` virtual text + gutter icons) or jump directly between errors with `<leader>nd` / `<leader>pd`.
2. Press `<leader>d` to read the full compiler/linter message (`clangd` + `cpplint`, `pyright` + `ruff`, `texlab`) or `<leader>ca` for quick fixes.
3. Press `<leader>R` to compile & run the file (or compile LaTeX PDF + preview), or open `<leader>t` to run `gdb`, `lldb`, `pytest`, `python -m pdb`, or `make`.

### Auto-Formatting & Language Servers

Whenever you save (`:w`), `init.lua` automatically formats the file using **`efm`** (for every real file buffer except `markdown`).

| Language | LSP (Parsing, Definitions, Hover) | Linters & Auto-Formatters (`efm`) |
| :--- | :--- | :--- |
| **C / C++** | `clangd` | `clang_format`, `cpplint` |
| **Python** | `pyright` | `ruff` (lint + format) |
| **LaTeX** | `texlab` | — |
| **Rust** | `rustaceanvim` | — |
| **Go** | `gopls` | `gofumpt`, `go_revive` |
| **Bash / Shell** | `bashls` | `shellcheck`, `shfmt` |
| **Dockerfile** | `docker_language_server` | `hadolint` |
| **YAML / JSON** | `yamlls`, `jsonls` | `fixjson` (`.json`), `prettier_d` (`.jsonc`) |
| **JS / TS / React / Vue / Svelte** | `ts_ls`, `emmet_language_server`, `tailwindcss` | `eslint_d`, `prettier_d` |
| **HTML / CSS / Markdown** | `emmet_language_server`, `tailwindcss` | `prettier_d` *(Markdown auto-format on save is skipped)* |
| **Lua / Java** | `lua_ls`, `jdtls` | `stylua` (Lua) |

### Fast Code Editing & Treesitter Folding `[Plugin Default]`

Your `init.lua` enables Treesitter syntax highlighting + folding across 24 languages and loads the `mini.nvim` editing suite:

| Feature | Useful Keys & Behavior |
| :--- | :--- |
| **Comment code** (`mini.comment`) | `gcc` toggles comment on current line; `gc` in Visual mode comments selection (context-aware for JSX/HTML/Vue/Svelte) |
| **Surround text** (`mini.surround`) | `sa<motion><char>` add surround (e.g. `saiw"` quotes a word), `sd<char>` delete surround, `sr<old><new>` replace surround |
| **Move lines/blocks** (`mini.move`) | `<M-h/j/k/l>` in Visual or Normal mode moves lines/selections left, down, up, or right |
| **Smart text objects** (`mini.ai`) | Expanded `a`/`i` targets: e.g., `ci"` (change inside quotes), `va(` (select around parens), `daf` / `cif` (function/call objects) |
| **Auto-pairs & guides** | `mini.pairs` auto-closes `()`, `[]`, `{}`, `""`; `mini.indentscope` highlights current scope; `mini.cursorword` highlights matching words; `mini.trailspace` highlights trailing spaces |
| **Code folding** (Treesitter) | All folds start open (`foldlevel=99`). Use `za` to toggle fold under cursor, `zc`/`zo` to close/open, `zM`/`zR` to close/open all folds |

---

## 8. DevOps & Git Workflows

### Reviewing & Staging Git Changes (`mini.diff` & `mini.git`)

Changed, added, and deleted lines appear as subtle `▎` signs in the left gutter.

| Key | Action | Source |
| :--- | :--- | :--- |
| `]h` / `[h` | Jump to **next** / **previous** changed Git hunk in the file | `[Custom]` |
| `<leader>hp` | Toggle inline **diff overlay** preview (shows old vs. new lines right in the buffer) | `[Custom]` |
| `<leader>hs` | **Stage** the Git hunk under the cursor (`ghgh`) | `[Custom]` |
| `<leader>hb` | Show Git **blame / commit details** for the line under cursor | `[Custom]` |

### DevOps File Support Built Into `init.lua`

- **Dockerfiles:** `docker_language_server` + `hadolint` catch best-practice issues and syntax errors directly as inline diagnostics.
- **Shell Scripts (`.sh` / `bash`):** `bashls` + `shellcheck` catch quoting bugs and subshell pitfalls; `shfmt` formats on save.
- **YAML / JSON:** `yamlls` and `jsonls` validate Kubernetes/Compose/CI configs; `fixjson` auto-formats JSON on save.
- **Go / Python Services:** `gopls` (`gofumpt`, `go_revive`) and `pyright` (`ruff`) provide full refactoring and linting.

### Practical DevOps Workflow Recipe

1. **Find the service/config fast:** Press `<leader>ff` (by filename) or `<leader>fg` (grep for an env var, port, or service name).
2. **Compare side-by-side:** Open a match in a vertical split (`<C-v>` inside `fzf-lua`, or `<leader>sv` + `<leader>ff`) and move between panes with `<C-h>` / `<C-l>`.
3. **Edit & verify:** Fix YAML/Dockerfile/Bash issues guided by `<leader>nd`/`<leader>d` diagnostics, then `:w` to auto-format (`shfmt`/`fixjson`).
4. **Inspect your diff:** Press `]h`/`[h` and `<leader>hp` to review every change inline.
5. **Run CLI tools without leaving Neovim:** Press `<leader>t` to pop open your floating terminal for `docker`, `kubectl`, `terraform`, or `git commit`, press `<C-q>` to hide it, or move directly into adjacent `tmux` panes with `<C-h/j/k/l>`.

---

## 9. Other Built-in Features (Jupyter/Molten, Obsidian, Sessions, PDFs)

### Jupyter Notebooks (`.ipynb`) with `jupytext` & `molten-nvim` `[Custom]`

Opening an `.ipynb` file automatically converts it to editable Markdown via `jupytext` (and creating a brand-new `.ipynb` file automatically initializes valid empty Jupyter v4 JSON first).

| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>mi` | Normal | Initialize Molten Python kernel (`:MoltenInit`) |
| `<leader>ml` | Normal | Evaluate current line (`:MoltenEvaluateLine`) |
| `<leader>mv` | Visual | Evaluate visually selected code (`:MoltenEvaluateVisual`) |
| `<leader>mr` | Normal | Re-evaluate current cell (`:MoltenReevaluateCell`) |
| `<leader>md` | Normal | Delete cell output (`:MoltenDelete`) |
| `<leader>mo` | Normal | Jump cursor into the floating Molten output window (`:MoltenEnterOutput`) |

### Obsidian & Markdown (`obsidian.nvim` & `render-markdown.nvim`) `[Custom]`

Opening any Markdown file automatically enables word wrap, `linebreak`, spellchecking (`]s`/`[s` to jump spelling errors, `z=` for suggestions), rich inline Markdown rendering (`render-markdown.nvim`), and lazy-loads `obsidian.nvim` if your `Notes` folder exists (`~/Documents/Notes`, or `/mnt/c/Users/*/Documents/Notes` on WSL/Ubuntu).

| Key | Action |
| :--- | :--- |
| `<leader>nn` | Create a new note in the `Notes` workspace |
| `<leader>nf` | Quick-switch / find a note (`fzf-lua`) |
| `<leader>ns` | Full-text search across notes |
| `<leader>nt` | Open or create today's daily note |
| `<leader>nw` | Switch Obsidian workspace |

### PDFs & Command-Line Completion

- **PDF Auto-Open `[Custom]`:** Opening any `.pdf` from `fzf-lua`, `:edit`, or `nvim-tree` (`<CR>`/`o`) automatically launches your OS default PDF viewer instead of showing raw binary bytes in a buffer.
- **Command-Line Tab Completion `[Core Vim]` + `[Custom]`:** In `:` mode, `blink.cmp` pops up completions automatically (`<C-k>`/`<C-j>` or `<Tab>`/`<S-Tab>`), and `wildmenu` lets you cycle options cleanly.

---

## 10. Quick-Reference Cheat Sheet (`init.lua` Custom Keymaps)

| Category | Key | Mode | Action |
| :--- | :--- | :--- | :--- |
| **Movement** | `k` / `j` | `n, x, o` | Move **Down** / **Up** (inverted, wrap-aware) |
| | `n` / `N` | `n` | Next / prev search match, centered |
| | `<C-d>` / `<C-u>` | `n` | Half-page down / up, centered |
| | `<Esc>` | `n` | Clear search highlights |
| | `J` | `n` | Join line below without moving cursor |
| **Clipboard / Edit** | `<leader>p` | `x` | Paste without overwriting yank register |
| | `<leader>x` | `n, v` | Delete without copying to register |
| | `<` / `>` | `v` | Indent left / right and reselect |
| | `<leader>pa` | `n` | Copy full file path to clipboard |
| **Windows / Splits** | `<leader>sv` / `<leader>sh` | `n` | Vertical / horizontal split |
| | `<leader>wc` / `<leader>wo` | `n` | Close current window / close other windows |
| | `<C-h/j/k/l>` | `n` | Navigate left / down / up / right (Neovim & tmux) |
| | `<C-Arrow>` | `n` | Resize current split |
| **Buffers / Files** | `<leader>bn` / `<leader>bp` | `n` | Next / previous buffer |
| | `<leader>bd` | `n` | Delete buffer (preserve window layout) |
| | `<leader>e` | `n` | Toggle `nvim-tree` file explorer |
| **Fuzzy Find** | `<leader>ff` / `<leader>fg` | `n` | Find files / live grep |
| | `<leader>fb` / `<leader>fh` | `n` | Find open buffers / help tags |
| | `<leader>fx` / `<leader>fX` | `n` | Document / workspace diagnostics |
| **LSP & Diagnostics** | `K` | `n` | Hover documentation |
| | `<leader>gd` / `<leader>gD` / `<leader>gS` | `n` | Definition (FZF / native / vsplit) |
| | `<leader>fr` / `<leader>ft` / `<leader>fi` | `n` | References / type defs / implementations |
| | `<leader>fs` / `<leader>fw` | `n` | Document / workspace symbols |
| | `<leader>ca` / `<leader>rn` / `<leader>oi` | `n` | Code action / rename / organize imports + format |
| | `<leader>d` / `<leader>D` | `n` | Cursor / line diagnostic float |
| | `<leader>nd` / `<leader>pd` | `n` | Next / previous diagnostic |
| | `<leader>q` / `<leader>ud` | `n` | Open diagnostic loclist / toggle diagnostics |
| **Completion** | `<C-Space>` | `i, c` | Show / hide completion menu |
| | `<C-k>` / `<C-j>` | `i, c` | Select next / previous completion item |
| | `<Tab>` / `<S-Tab>` | `i, c` | Next / previous item (and snippet jump in `i`) |
| | `<CR>` | `i, c` | Accept selected completion (or fallback) |
| **Terminal & Run** | `<leader>t` | `n` | Toggle floating terminal |
| | `<Esc><Esc>` | `t` | Enter Terminal Normal mode |
| | `<C-q>` | `t` | Hide floating terminal |
| | `<leader>R` | `n` | Save and run current file in bottom split |
| **Git** | `]h` / `[h` | `n` | Next / previous git hunk |
| | `<leader>hp` / `<leader>hs` / `<leader>hb` | `n` | Diff overlay / stage hunk / git blame |
| **Molten (Jupyter)** | `<leader>mi/ml/mv/mr/md/mo` | `n` (`v` for `mv`) | Init / eval line / eval visual / re-eval / delete / output |
| **Obsidian** | `<leader>nn/nf/ns/nt/nw` | `n` | New / find / search / today / workspace |
