# Neovim Config: C/C++, Python, Java, LaTeX

A small, plugin-free, modular Neovim configuration. Language support comes entirely from Neovim's built-in LSP client (**Neovim 0.11+**) and external language servers.

| Language | Completion & errors | Run / build key |
|---|---|---|
| C / C++ | `clangd` | `<leader>r` compiles with g++ and runs |
| Python | `pylsp` | `<leader>r` runs `python3` |
| Java | `jdtls` | `<leader>r` runs `java File.java` |
| LaTeX | syntax highlighting + spell check only (no language server) | `<leader>lb` / `<leader>r` builds with `pdflatex` |

Leader key: **Space**.

---

## Contents

1. [Layout](#1-layout)
2. [Installation](#2-installation)
3. [Requirements](#3-requirements)
4. [How it works](#4-how-it-works)
5. [Module reference](#5-module-reference)
6. [Language servers](#6-language-servers)
7. [Per-language settings](#7-per-language-settings)
8. [Movement keys](#8-movement-keys)
9. [Keymap cheat sheet](#9-keymap-cheat-sheet)
10. [LaTeX workflow](#10-latex-workflow)
11. [Adding a language](#11-adding-a-language)
12. [Troubleshooting](#12-troubleshooting)

---

## 1. Layout

```
~/.config/nvim/
├── init.lua                    load order + leader key
├── lua/config/
│   ├── options.lua             editor settings
│   ├── colors.lua              colourscheme
│   ├── statusline.lua          statusline with coloured mode block
│   ├── lsp.lua                 which servers to enable + LSP keys
│   ├── completion.lua          autocomplete popup, Tab / Enter
│   ├── diagnostics.lua         how errors are displayed
│   ├── explorer.lua            file tree, :find, grep
│   ├── autocmds.lua            format on save, yank flash, restore cursor
│   └── keymaps.lua             general keys + movement remap
├── lsp/
│   ├── clangd.lua              C / C++ server definition
│   ├── pylsp.lua               Python server definition
│   └── jdtls.lua               Java server definition
└── after/ftplugin/
    ├── python.lua              Python run key
    ├── java.lua                Java run key
    └── tex.lua                 LaTeX settings, build / view / clean keys
```

## 2. Installation

```bash
# back up any existing config first
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null

mkdir -p ~/.config/nvim
cp -r init.lua lua lsp after ~/.config/nvim/
nvim
```

If you downloaded the files individually and one is named `init_1.lua`, rename it to `init.lua`.

## 3. Requirements

| Tool | Needed for | Install (Ubuntu) |
|---|---|---|
| Neovim **0.11+** | everything | `nvim --version` |
| `gcc`, `g++`, `clangd` | C / C++ | `sudo apt install build-essential clangd` |
| `python3`, `pylsp` | Python | `sudo apt install python3-pylsp` |
| JDK (`javac`) and `jdtls` | Java | `sudo apt install openjdk-25-jdk`; install jdtls manually |
| TeX Live (`pdflatex`) | LaTeX builds | `sudo apt install texlive-latex-extra` |
| `xdg-open` + a PDF viewer | `<leader>lv` | usually preinstalled |
| `xclip` or `wl-clipboard` | system clipboard (`clipboard=unnamedplus`) | `sudo apt install xclip` (X11) or `wl-clipboard` (Wayland) |
| `ripgrep` | fast `:grep` (optional) | `sudo apt install ripgrep` |

Check what is installed:

```bash
for c in nvim gcc g++ clangd python3 pylsp java javac jdtls pdflatex xdg-open rg; do
  printf '%-12s' "$c"; command -v "$c" || echo "NOT FOUND"
done
```

A language server is enabled only if its program is on your `PATH`. A missing tool means that language has no LSP, with no errors.

---

## 4. How it works

Neovim adds `~/.config/nvim` to its **runtimepath** and treats three folders specially:

| Folder | Behaviour |
|---|---|
| `lua/` | `require("config.options")` loads `lua/config/options.lua`. |
| `lsp/` | Each `lsp/<name>.lua` returning a table defines a language server (Neovim 0.11+). |
| `after/ftplugin/` | `after/ftplugin/<filetype>.lua` runs automatically for every file of that type. Everything in it is buffer-local. |

`init.lua` sets the leader key first, then loads the modules in this order: options, colors, statusline, lsp, completion, diagnostics, explorer, autocmds, keymaps.

---

## 5. Module reference

### `options.lua`

| Setting | Effect |
|---|---|
| `number` + `relativenumber` | Current line shows its number; others show distance from the cursor. |
| `cursorline`, `signcolumn = "yes"` | Highlight the current line; keep the gutter always visible. |
| `termguicolors` | 24-bit colour. |
| `scrolloff = 8` | 8 lines of context above and below the cursor. |
| `wrap = false`, `showmode = false` | No soft wrap (except LaTeX); the statusline shows the mode. |
| `tabstop = 4`, `shiftwidth = 4`, `expandtab`, `smartindent` | Tab inserts 4 spaces; automatic indent. |
| `ignorecase` + `smartcase` | Case-insensitive search unless you type a capital. |
| `splitright`, `splitbelow` | Splits open right / below. |
| `undofile` | Undo history persists after closing a file. |
| `updatetime = 250`, `mouse = "a"` | Faster events; mouse enabled. |
| `completeopt` | Popup always shown, nothing pre-selected, documentation popup on. |
| `vim.g.tex_flavor = "latex"` | `.tex` files are always LaTeX, never plain TeX. |
| `clipboard = "unnamedplus"` | Yanks and deletes go to the **system clipboard**, and pastes read from it. Needs `xclip` or `wl-clipboard`. |

### `colors.lua`
Sets the built-in `habamax` colourscheme. Other built-ins: `retrobox`, `sorbet`, `lunaperche`, `default`. Run `:colorscheme ` and press Tab to browse them.

### `statusline.lua`
- Draws a coloured mode block (NORMAL, INSERT, VISUAL, V-LINE, V-BLOCK, COMMAND, REPLACE, TERMINAL), then the file name, `[+]` modified and `[RO]` read-only flags.
- On the right: error and warning counts, filetype, `line:column`, and percentage through the file.
- Block colours are read from the current theme's diagnostic colours, so they always match the colourscheme. A `ColorScheme` autocommand redefines them after any `:colorscheme` change.

### `lsp.lua`
- A table maps each server name to its executable: `clangd`, `pylsp`, `jdtls`. A server is enabled with `vim.lsp.enable()` only if its executable exists.
- On `LspAttach` (a server attaches to a buffer), it sets two buffer-local keys: `gd` (go to definition) and `<leader>f` (format).
- Neovim 0.11 also provides by default: `K` hover, `grn` rename, `gra` code action, `grr` references, `gri` implementations, `<C-w>d` diagnostic under cursor, `]d` / `[d` next / previous diagnostic.

### `completion.lua`
- On `LspAttach`, if the server supports completion, its trigger characters are replaced with every letter plus `_ . : >`. The popup therefore appears while you type, not only after `.` or `::`. Neovim's built-in `vim.lsp.completion` is then enabled with `autotrigger`.
- A `texlab` branch also adds `\ { , /` as triggers. It has no effect unless you add a texlab server (see [section 11](#11-adding-a-language)).
- **Tab / Shift-Tab**: next / previous popup item; otherwise jump between snippet placeholders; otherwise a normal Tab.
- **Enter**: accepts the highlighted item; with nothing selected it inserts a normal newline. `<C-e>` closes the popup without accepting.

### `diagnostics.lua`
- Shows messages as `●` text at the end of the line, `E` / `W` / `I` / `H` signs in the gutter, and underlines.
- `update_in_insert = false`: diagnostics refresh after you leave insert mode, not while typing.
- Errors sort before warnings; the float popup has a rounded border and names the source.
- `<leader>d` full message popup · `<leader>dl` toggle full-line messages · `<leader>dq` send all diagnostics to the quickfix list.

### `explorer.lua`
- **File tree**: netrw with the banner hidden, tree view, 25% width. `<leader>e` toggles it.
- **Find**: `path+=**` makes `:find` search every subfolder. `<leader>ff` starts `:find`; press Tab to cycle matches. `<leader>fb` lists buffers and prompts for one.
- **Grep**: uses ripgrep when installed (`--vimgrep --smart-case`). `<leader>fg` starts `:silent grep `; results open in the quickfix window automatically.
- `wildignore` hides build clutter (`*.o`, `*.out`, `*.class`, `*.pyc`, `__pycache__`, `.git`, `build/`, and LaTeX aux files).

### `autocmds.lua`
- **Format on save** for `c`, `cpp`, `python`, `java`: runs `vim.lsp.buf.format` (2 s timeout) when an attached server supports formatting. LaTeX is deliberately excluded. If no server can format, nothing happens.
- **Yank flash**: briefly highlights text you copy.
- **Restore cursor**: reopens a file at the line you left it on.

### `keymaps.lua`
See [section 8](#8-movement-keys) for the movement remap. Other keys: `<Esc>` clears search highlight, `<leader>w` saves, and in visual mode `J` / `K` move the selected lines down / up (re-indenting them).

---

## 6. Language servers

Each file in `lsp/` returns a table with `cmd`, `filetypes`, and a way to find the project root.

### `clangd.lua` (C / C++)
Runs `clangd --background-index --header-insertion=never`. Background indexing makes project-wide navigation fast; `header-insertion=never` stops it adding `#include` lines when you accept a completion. The project root is the folder containing `compile_commands.json`, `.clangd`, `.clang-format`, or `.git`. For larger projects, generate `compile_commands.json` (CMake: `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`).

### `pylsp.lua` (Python)
Runs `pylsp` (python-lsp-server). Root markers: `pyproject.toml`, `setup.py`, `setup.cfg`, `requirements.txt`, `.git`.
Which features you get (lint warnings, formatting) depends on the pylsp plugins installed in your environment, for example pyflakes / pycodestyle for linting and autopep8, yapf or black for formatting. If `<leader>f` does nothing in Python files, no formatter plugin is installed. Activate your virtual environment *before* starting Neovim so pylsp sees your packages.

### `jdtls.lua` (Java)
- `cmd` is a function: jdtls needs a separate data folder for each project, so it builds `~/.cache/nvim/jdtls/<project-folder-name>` automatically.
- `root_dir` is a function: it walks up from the file looking for `pom.xml`, `build.gradle`, `build.gradle.kts`, `settings.gradle`, `mvnw`, `gradlew`, or `.git`. If none is found, it uses the file's own folder, so a single loose `.java` file still works. For unnamed buffers it uses the current directory.
- The first open in a project is slow (up to ~30 s) while jdtls indexes.

---

## 7. Per-language settings

### `python.lua`
`<leader>r` saves and runs `python3 %`.

### `java.lua`
`<leader>r` saves and runs `java %`, Java's single-file source mode (JDK 11+). It needs a **full JDK**, not just the runtime. For Maven or Gradle projects use `:!mvn exec:java` or `:!gradle run` instead.

### `tex.lua`
- **Prose settings**: soft wrap at word boundaries with indented wrap lines, spell check (`spelllang = "en"`), 2-space indent, `conceallevel = 0` (set to `2` to render `\alpha` etc. as symbols).
- **Spelling keys (built in)**: `]s` / `[s` next / previous misspelling, `z=` suggestions, `zg` add word to dictionary.
- **Screen-line movement**: `l` → `gj` and `h` → `gk` (normal mode, this buffer only), so down and up follow wrapped lines on your remapped layout.
- **`<leader>lb` and `<leader>r`**: save, then run `pdflatex -interaction=nonstopmode -halt-on-error` on the file from its own folder. The PDF appears next to the `.tex` file.
- **`<leader>lv`**: opens the PDF with `xdg-open` (your default PDF viewer); warns if the PDF doesn't exist yet.
- **`<leader>lc`**: deletes `.aux`, `.log`, `.out`, `.toc`, `.nav`, `.snm` for the current file. The PDF is kept.

To change which viewer opens, set your default with `xdg-mime default <viewer>.desktop application/pdf`, or replace `xdg-open` in `tex.lua` with your viewer's command.

---

## 8. Movement keys

Movement is remapped in `keymaps.lua` for normal, visual, and operator-pending modes:

| Key | Direction | Equivalent to |
|---|---|---|
| `h` | up | `k` |
| `j` | left | `h` |
| `k` | right | `l` |
| `l` | down | `j` |

Because operator-pending mode is included, operators follow the same keys: `dl` deletes the current and the next line, `dk` deletes one character to the right, and so on.

Split navigation matches:

| Key | Action |
|---|---|
| `<C-j>` | window to the left |
| `<C-l>` | window below |
| `<C-h>` | window above |
| `<C-k>` | window to the right |

Notes:
- The remaps are non-recursive, so swapping letters does not loop.
- After `<C-w>`, the letters keep their standard meaning (`<C-w>h` = left window). The split mappings are written in those terms.
- `K` (hover docs), `J` (join lines), `H` / `L` (screen top / bottom), and the visual-mode `J` / `K` line-moving keys are **not** remapped, so they keep the standard letters.
- Buffers with their own mappings (help, netrw, quickfix) still react to the remapped keys because they use normal movement commands. A plugin that hard-codes `hjkl` would not.
- In LaTeX files, `l` and `h` are further remapped to `gj` / `gk` (see above).

---

## 9. Keymap cheat sheet

**General**

| Key | Action |
|---|---|
| `<Esc>` | Clear search highlight |
| `<leader>w` | Save |
| `<leader>r` | Run / build current file (C++, Python, Java, LaTeX) |
| `<leader>e` | Toggle file explorer |
| `<leader>ff` | Find a file by name |
| `<leader>fb` | Switch buffer |
| `<leader>fg` | Grep the project |
| Visual `J` / `K` | Move selected lines down / up |

**LSP**

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `K` | Hover documentation |
| `grr` / `gri` | References / implementations |
| `grn` | Rename |
| `gra` | Code action |
| `<leader>f` | Format file |

**Diagnostics**

| Key | Action |
|---|---|
| `]d` / `[d` | Next / previous diagnostic |
| `<leader>d` | Full message popup |
| `<leader>dl` | Toggle full-line messages |
| `<leader>dq` | All diagnostics to quickfix |

**Completion (insert mode)**: `Tab` / `Shift-Tab` move through items, `Enter` accepts, `<C-e>` dismisses.

**LaTeX (`.tex` only)**

| Key | Action |
|---|---|
| `<leader>lb` | Build PDF |
| `<leader>lv` | Open PDF |
| `<leader>lc` | Clean auxiliary files |
| `]s` `[s` `z=` | Spelling: next, previous, suggestions |

**Quickfix**: `:copen`, `:cclose`, `:cnext`, `:cprev`.

---

## 10. LaTeX workflow

This config builds with plain `pdflatex`, with no language server and no `latexmk`:

1. Open a `.tex` file; spell check and soft wrap turn on.
2. `<leader>lb` builds. Output is printed in the command area; press Enter to return. The build stops at the first error (`-halt-on-error`).
3. `<leader>lv` opens the PDF.
4. `<leader>lc` removes the auxiliary files.

Limitations of a single `pdflatex` run:
- Cross-references, `\tableofcontents`, and citation numbers need **two or more runs**. Press `<leader>lb` twice.
- Bibliographies need `bibtex` or `biber` run manually between passes. For anything bibliography-heavy, consider switching the build command to `latexmk -pdf`, which handles all of this automatically.
- `<leader>lc` does not delete `.bbl`, `.blg`, `.fls`, `.fdb_latexmk` or `.synctex.gz`.
- There is no LaTeX completion or lint. Adding `texlab` fixes this ([section 11](#11-adding-a-language)).

---

## 11. Adding a language

Example: add the `texlab` language server for LaTeX completion and linting.

1. Create `lsp/texlab.lua`:
   ```lua
   return {
     cmd = { "texlab" },
     filetypes = { "tex", "plaintex", "bib" },
     root_markers = { ".latexmkrc", ".texlabroot", ".git" },
   }
   ```
2. Add it to the table in `lua/config/lsp.lua`:
   ```lua
   texlab = "texlab",
   ```
3. The `texlab` trigger characters in `completion.lua` then become active.
4. Optional: add per-language options or keys in `after/ftplugin/<filetype>.lua`, and add the filetype to `format_on_save` in `autocmds.lua`.

The same three steps work for any server (rust-analyzer, lua-language-server, ...).

---

## 12. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Error about `vim.lsp.config` / `vim.lsp.enable` | Neovim older than 0.11. |
| No completion or errors in a language | Run `:lsp` or `:checkhealth vim.lsp`. If the server is not listed, it isn't installed / on `PATH`, or the filetype is wrong (`:set ft?`). |
| `<leader>d` or `<leader>f` feels delayed | They are prefixes of longer keys (`<leader>dl`, `<leader>dq`, `<leader>ff`, `<leader>fb`, `<leader>fg`), so Neovim waits for `timeoutlen` (1 s by default) before firing. Lower it with `vim.opt.timeoutlen = 400`, or use a different key for the short mapping. |
| `<leader>f` does nothing in Python | No formatter plugin installed for pylsp (autopep8, yapf, black). |
| Java feels frozen on first open | Normal: jdtls indexes for up to ~30 s. |
| `<leader>r` in Java: "invalid" or `javac` not found | Only a JRE is installed. Install `openjdk-25-jdk`. |
| Java errors about class file version | JDK too old for this jdtls build. |
| Clipboard warning on startup / yank | Install `xclip` (X11) or `wl-clipboard` (Wayland), or remove the `clipboard` line in `options.lua`. |
| LaTeX references show `??` | Run `<leader>lb` a second time. |
| `<leader>lv` says PDF not found | Build first; check the build for errors. |
| Movement feels wrong in a LaTeX file | `tex.lua` maps `l` / `h` to screen-line movement in normal mode only. |
| Statusline colours look off after a theme change | Restart Neovim; `:colorscheme` should recolour it automatically. |

For logs: `:messages`, `:checkhealth vim.lsp`, and `~/.local/state/nvim/lsp.log`.
