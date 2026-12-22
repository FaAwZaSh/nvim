# Debloated Neovim Configuration (`nvim-current`)

This directory holds a debloated, redundancy-free derivative of root [`init.lua`](file:///home/faawzash/.config/nvim/init.lua) and [`nvim-pack-lock.json`](file:///home/faawzash/.config/nvim/nvim-pack-lock.json), audited for Neovim `v0.12.2` and upcoming `v0.13` compatibility (see [`neovim-0.13-compatibility.md`](file:///home/faawzash/.config/nvim/docs/research/neovim-0.13-compatibility.md)).

- **Config:** [`nvim-current/init.lua`](file:///home/faawzash/.config/nvim/nvim-current/init.lua)
- **Lockfile:** [`nvim-current/nvim-pack-lock.json`](file:///home/faawzash/.config/nvim/nvim-current/nvim-pack-lock.json)
- Root `init.lua`, root `nvim-pack-lock.json`, and installed plugins under `~/.local/share/nvim/site/pack/` were left untouched.

---

## Table of Contents

1. [At a Glance (`init.lua` vs `nvim-current/init.lua`)](#1-at-a-glance-initlua-vs-nvim-currentinitlua)
2. [Prerequisites, Setup & Migration](#2-prerequisites-setup--migration)
3. [What Was Removed](#3-what-was-removed)
4. [What Was Added](#4-what-was-added)
5. [What Was Changed / Simplified](#5-what-was-changed--simplified)
6. [Neovim 0.12.2 → 0.13 Upgrade Compatibility](#6-neovim-0122--013-upgrade-compatibility)
7. [Neovim Basics in 2 Minutes](#7-neovim-basics-in-2-minutes)
8. [General Movement & Editing Quirks](#8-general-movement--editing-quirks)
9. [Windows, Buffers & Directory Traversal](#9-windows-buffers--directory-traversal)
10. [Fuzzy Finding Everything (`fzf-lua`)](#10-fuzzy-finding-everything-fzf-lua)
11. [Opening Terminals & Running Code](#11-opening-terminals--running-code)
12. [Writing, Parsing & Troubleshooting Code](#12-writing-parsing--troubleshooting-code)
13. [DevOps, Git, Sessions & PDFs](#13-devops-git-sessions--pdfs)
14. [Quick-Reference Cheat Sheet (`nvim-current/init.lua` Custom Keymaps)](#14-quick-reference-cheat-sheet-nvim-currentinitlua-custom-keymaps)

---

## 1. At a Glance (`init.lua` vs `nvim-current/init.lua`)

| Metric | Root `init.lua` | `nvim-current/init.lua` | Delta |
| :--- | ---: | ---: | ---: |
| Total lines | 1,161 | 905 | −256 (−22.0%) |
| Code lines (non-blank, non-comment) | 976 | 775 | −201 (−20.6%) |
| Comment lines | 58 | 37 | −21 (−36.2%) |
| Blank lines | 127 | 93 | −34 (−26.8%) |
| File size (UTF-8 bytes) | 36,151 | 27,664 | −8,487 (−23.5%) |
| Plugins (`vim.pack` / lockfile) | 18 | 12 | −6 |
| `mini.nvim` modules | 15 | 13 | −2 (replaced with native Lua/core) |
| Enabled LSP servers (incl. `efm`) | 14 | 11 | −3 (plus `rustaceanvim` plugin removed) |
| `efm` languages | 18 | 15 | −3 |
| Treesitter `ensure_installed` parsers | 24 | 21 | −3 |
| `vim.keymap.set` calls | 74 | 64 | −11 removed, +1 added |

---

## 2. Prerequisites, Setup & Migration

### Core Requirements (Linux / Artix / WSL-Ubuntu / Windows)

- **Neovim `v0.12.2+`** (uses built-in `vim.pack`, `vim.lsp.config`/`vim.lsp.enable`, native `gc`/`gcc`, and `vim.hl.hl_op` guard for `v0.13+`).
- **Git** (used by `vim.pack` to clone/update plugins).
- **Nerd Font** in your terminal (for `lualine`, `mini.icons`, `blink.cmp`, and diagnostic gutter signs).
- **C compiler + `tree-sitter-cli`** (required by `nvim-treesitter` `main` branch to compile parsers).
- **`ripgrep` (`rg`) and `fzf`** (recommended for `fzf-lua` live grep and file finding).
- **System clipboard tool** (e.g., `xclip`/`xsel` on X11, `wl-clipboard` on Wayland, `win32yank.exe` on WSL/Windows) for `clipboard:append("unnamedplus")`.
- **Cross-platform runner dependencies** (only for languages you run via `<leader>R`): `python3` (or `python` on Windows), `gcc`, `g++`, `cargo`, `go`, `node`, `lua`, `javac`/`java`, `pdflatex` + `xdg-open` (or `start` on Windows).

### Language Servers, Formatters & Linters

Install via `:Mason` or your OS package manager:

- **LSP servers (11):** `lua_ls`, `pyright`, `bashls`, `ts_ls`, `clangd`, `jsonls`, `yamlls`, `docker_language_server`, `jdtls`, `texlab`, `efm`.
- **`efm` tools:** `stylua`, `ruff`, `prettier_d`, `eslint_d`, `fixjson`, `shellcheck`, `shfmt`, `cpplint`, `clang-format`, `gofumpt`, `go-revive`, `hadolint`.

### Using `nvim-current/` on This Machine

> [!WARNING]
> **Stale Plugin Folders Trigger `vim.pack` Lockfile Repair:** If you copy `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` over your active Neovim config while the 6 removed plugin directories still exist under `~/.local/share/nvim/site/pack/core/opt/`, `vim.pack` prints `Repaired corrupted lock data for plugins: jupytext.nvim, melange-nvim, molten-nvim, obsidian.nvim, render-markdown.nvim, rustaceanvim` and re-adds them to `nvim-pack-lock.json` on startup.

To migrate cleanly:

1. Back up your current root `init.lua` and `nvim-pack-lock.json` (already tracked in git).
2. Copy `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` into `~/.config/nvim/`.
3. Remove the 6 dropped plugin directories from disk with Neovim:
   ```vim
   :lua vim.pack.del({ "jupytext.nvim", "melange-nvim", "molten-nvim", "obsidian.nvim", "render-markdown.nvim", "rustaceanvim" })
   ```
   (Or delete those 6 folders under `~/.local/share/nvim/site/pack/core/opt/` before launching Neovim.)
4. If you want to test `nvim-current/` without overwriting root config, keep using `XDG_CONFIG_HOME` pointing at a temporary directory containing copies of `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json`.

---

## 3. What Was Removed

| Category | Removed Items | Notes |
| :--- | :--- | :--- |
| **Plugins (6)** | `melange-nvim`, `obsidian.nvim`, `jupytext.nvim`, `molten-nvim`, `render-markdown.nvim`, `rustaceanvim` | Dropped from `vim.pack.add`, `nvim-pack-lock.json`, and `PackChanged` (`molten-nvim` `UpdateRemotePlugins` hook removed). |
| **`mini.nvim` modules (2)** | `mini.comment`, `mini.bufremove` | Replaced with native Neovim `gc`/`gcc` + `vim.filetype.get_option` and local `buf_delete_keep_layout()`. Remaining 13 modules kept. |
| **LSP servers (3)** | `gopls`, `tailwindcss`, `emmet_language_server` | Also removed `vim.g.rustaceanvim` (`rustaceanvim` plugin). **`efm` `go` (`gofumpt`, `go_revive`) was intentionally kept.** |
| **`efm` filetypes / tools (3)** | `markdown` (`prettier_d`), `vue` (`eslint_d`, `prettier_d`), `svelte` (`eslint_d`, `prettier_d`) | `go`, `c`, `cpp`, `css`, `dockerfile`, `html`, `javascript`, `javascriptreact`, `json`, `jsonc`, `lua`, `python`, `sh`, `typescript`, `typescriptreact` remain (15 total). |
| **Treesitter parsers (3)** | `c_sharp`, `vue`, `svelte` | **`rust` and `go` parsers were kept.** **`markdown` and `markdown_inline` were kept strictly for Neovim LSP hover (`K`) rendering.** `vimdoc` was kept (required by `:helptags` on Neovim 0.13). |
| **Options (6)** | `termguicolors = true`, `conceallevel = 2`, `concealcursor = ""`, `backup = false`, `ttimeoutlen = 50`, `wildmenu = true` | `conceallevel = 2` was only for Obsidian/`render-markdown`. The other 5 match Neovim defaults (and `termguicolors` is auto-detected by the core TUI on `v0.12.2` and `v0.13`). |
| **Autocmds & Hooks** | `*.ipynb` `BufReadCmd`/`BufNewFile` initializer, `PackChanged` `molten-nvim` handler, `markdown` `once` lazy-load autocmd for Obsidian, `markdown` from the `wrap`/`linebreak`/`spell` `FileType` autocmd, `markdown` skip inside `BufWritePre` | `wrap`/`linebreak`/`spell` remains active for `text` and `gitcommit`. |
| **Globals, Functions & Settings** | `nvim_venv_py` / `vim.g.python3_host_prog`, `vim.g.molten_*`, `vim.g.rustaceanvim`, `get_notes_path()`, `load_obsidian()`, `obsidian_cmd()`, `blink.cmp` markdown `auto_show` suppression, `diagnostic_signs` intermediate table | `blink.cmp` now uses `menu = { auto_show = true }` uniformly. |
| **Keymaps (11)** | Molten: `<leader>mi`, `<leader>ml`, `<leader>mv`, `<leader>mr`, `<leader>md`, `<leader>mo`<br>Obsidian: `<leader>nn`, `<leader>nf`, `<leader>ns`, `<leader>nt`, `<leader>nw` | All other keymaps preserved verbatim (including inverted `k`/`j`). |
| **Dead Code & Comments** | Commented `melange-nvim` theme block & lualine line, commented `update_focused_file` block in `nvim-tree`, obsolete Obsidian/Molten comments, redundant `noremap = true` flags, empty `vim.lsp.config(server, {})` loop | Replaced repeated inline comments with concise section headers. |

> [!NOTE]
> **Intentionally Kept Rust/Go/Markdown Pieces:** Only the Rust/Go **LSPs/plugins** (`rustaceanvim`, `gopls`) were removed — `rust` and `go` remain in Treesitter `ensure_installed` and in `<leader>R` (`cargo run`, `go run`), and `go` (`gofumpt`, `go_revive`) remains in `efm`. `markdown` and `markdown_inline` Treesitter parsers remain strictly so LSP hover floats (`K`) render properly.

---

## 4. What Was Added

| Addition | Location / Key | Purpose |
| :--- | :--- | :--- |
| **`buf_delete_keep_layout(bufnr)`** | `<leader>bd` | Native replacement for `mini.bufremove`. Refuses to delete a modified buffer (emits a `WARN` notification instead of discarding unsaved work), swaps every window showing the buffer to the alternate/next listed buffer (preserving split layout), and creates a fresh listed empty buffer if it was the last listed buffer. |
| **Native `commentstring` hook** | `vim.filetype.get_option` | Wraps the previous `vim.filetype.get_option` to call `require("ts_context_commentstring.internal").calculate_commentstring({ key = filetype })` when `option == "commentstring"`, enabling context-aware commenting (e.g., JSX `{/* %s */}` vs TS `// %s`) with built-in `gc`/`gcc` while bypassing `mini.comment` and `ts_context_commentstring`'s deprecated `nvim_buf_get_option` path. |
| **`format_with_efm(bufnr)`** | Shared helper | Checks `nvim_buf_is_valid(bufnr)` and verifies an `efm` client is attached before running `vim.lsp.buf.format({ bufnr = bufnr, timeout_ms = 2000, filter = function(c) return c.name == "efm" end })`. Reused by both `BufWritePre` and `<leader>oi`. |
| **`fzf(fn, opts)`** | Local helper | Eliminates repetitive anonymous wrapper closures across all 12 `fzf-lua` keymaps. |
| **Trim trailing whitespace** | `<leader>ut` | Calls `MiniTrailspace.trim()`. Verified collision-free with `<leader>ud` and `<leader>t` (no `<leader>t*` timeout delay). |
| **`vim.g.loaded_nvim_dir_plugin = true`** | Top of file | Prevents Neovim 0.13's built-in `dir.lua` from shadowing `nvim-tree.lua` when opening directories directly (e.g., `nvim .`). Harmless no-op on `v0.12.2`. |
| **`TreeSitterConfig` nil guard** | `FileType` autocmd | Checks `local lang = vim.treesitter.language.get_lang(args.match); if lang and ... then vim.treesitter.start(args.buf, lang) end` so unknown filetypes never raise a Lua error. |
| **`FloatingTermLeave` augroup & `close_floating_term()`** | Floating terminal | Reuses a single `FloatingTermLeave` augroup (cleared on each open) instead of leaking `FloatingTermLeave_<win>` augroups on every open/close cycle, and shares `close_floating_term()` between toggle, `BufLeave`, and `<C-q>`. |

---

## 5. What Was Changed / Simplified

| Area | Before (root `init.lua`) | After (`nvim-current/init.lua`) |
| :--- | :--- | :--- |
| **`vim.pack.add` & leader order** | Two separate `vim.pack.add()` calls; `mapleader` set after options/plugins | `mapleader`/`maplocalleader` set at top; single `vim.pack.add({ ... })` call with `tokyonight.nvim` first, placed right after `PackChanged` |
| **Plugin URLs** | 4 plugins used `https://www.github.com/...`; `mini.nvim` used `echasnovski/mini.nvim` | Normalized `www.github.com` → `github.com` in both `init.lua` and `nvim-pack-lock.json`, and updated `echasnovski/mini.nvim` → `nvim-mini/mini.nvim` (official renamed GitHub org) |
| **Transparency highlights** | `FloatingTermNormal`/`FloatingTermBorder` re-set on every `FloatingTerminal()` call; `ColorScheme` autocmd had no `group` | Moved both groups into `set_transparent()` and attached `ColorScheme` autocmd to `UserConfig` augroup |
| **`diffopt` `linematch`** | `vim.opt.diffopt:append("linematch:60")` produced duplicate `linematch:40,linematch:60` | `vim.opt.diffopt:remove("linematch:40")` followed by `vim.opt.diffopt:append("linematch:60")` |
| **`buffer =` option** | Deprecated `buffer = bufnr` in `vim.keymap.set` (deprecated in 0.12) and `buffer = terminal_state.buf` in `nvim_create_autocmd` (deprecated in 0.13) | Switched to `buf = ...` everywhere (supported on both `v0.12.2` and `v0.13`) |
| **`<leader>oi` (Organize Imports)** | Passed silently-ignored `bufnr = bufnr` to `vim.lsp.buf.code_action()`, and delayed `vim.lsp.buf.format({ bufnr = bufnr })` had no `efm` filter or validity guard | Dropped dead `bufnr` key and switched delayed format to `format_with_efm(bufnr)` |
| **`mini.*` setup** | 15 individual `require("mini.*").setup({})` lines | Single loop for the 9 default-config modules (`ai`, `move`, `surround`, `cursorword`, `indentscope`, `pairs`, `trailspace`, `notify`, `icons`) plus dedicated blocks for `clue`, `sessions`, `diff`, `git` |
| **`efm` config** | Duplicated 18-item `filetypes` list and `settings.languages` table | Single-sourced `filetypes = vim.tbl_keys(languages)` (15 languages) |
| **LSP server config boilerplate** | Listed 14 servers with empty `vim.lsp.config(server, {})` calls | Removed redundant empty `vim.lsp.config(server, {})` calls; `nvim-lspconfig`'s `lsp/<server>.lua` plus `vim.lsp.config["*"]` (`capabilities`) supply everything automatically for `vim.lsp.enable({ ... })` |
| **`TextYankPost` highlight** | Kept `if vim.hl.hl_op then vim.hl.hl_op() else vim.hl.on_yank() end` | Kept unchanged — avoids `vim.hl.on_yank` deprecation on Neovim 0.13 while staying compatible with `v0.12.2` |
| **`nvim_create_autocmd("BufWritePre")`** | Checked `buftype`, `markdown` filetype, `modifiable`, buffer name, and inline `efm` loop | Checks `buftype`, `modifiable`, and buffer name, then delegates to `format_with_efm(args.buf)` |

---

## 6. Neovim 0.12.2 → 0.13 Upgrade Compatibility

Audited against Neovim `release-0.13` (`v0.13.1`) and `master` (`v0.14.0-dev`) primary sources in [`neovim-0.13-compatibility.md`](file:///home/faawzash/.config/nvim/docs/research/neovim-0.13-compatibility.md).

> **Headline verdict:** **No hard breakage** prevents upgrading from `v0.12.2` to `v0.13.x` for any core utility or kept plugin in `nvim-current/init.lua`. The only removed feature relevant to the plugin set is `BufModifiedSet` (already guarded by `nvim-tree.lua` via `vim.fn.has("nvim-0.13")`).

### Core API & UX Changes Worth Knowing

| Topic | Status on `v0.13` | Notes / Action |
| :--- | :--- | :--- |
| **`vim.hl.on_yank` → `vim.hl.hl_op`** | Deprecated in 0.13 (removal 0.14) | Already guarded (`if vim.hl.hl_op then ... else vim.hl.on_yank() end`). |
| **`buffer` → `buf` option** | `keymap.set` deprecated in 0.12; `nvim_create_autocmd` deprecated in 0.13 | Already updated to `buf = ...` in `nvim-current/init.lua`. |
| **`code_action({ bufnr = ... })`** | Silently ignored in 0.12.2 & 0.13 | Already removed dead `bufnr` key in `<leader>oi`. |
| **`diffopt` `linematch`** | Default is `linematch:40` in both 0.12.2 & 0.13 | Already fixed to remove `linematch:40` before appending `linematch:60`. |
| **`Q` / Visual `Q` multi-cursor** | **UX change in 0.13** | Native multi-cursor replaces `Q` macro replay (`q=`/`'follow'`, `CTRL-L` clears, `gQ` restores, `zq` places cursors on motion targets). `nvim-current/init.lua` does not remap `Q`; check `:help news-0.13` if you want to restore macro replay. |
| **`dir.lua` replaces `netrw`** | **UX change in 0.13** | `nvim-tree.lua` does not disable `dir.lua` yet; `nvim-current/init.lua` sets `vim.g.loaded_nvim_dir_plugin = true` so `nvim .` stays with `nvim-tree.lua`. |
| **`vim.pack` enhancements** | Backward-compatible | Adds `:packupdate`, `:packdel`, `'packlockfile'` option, `pkg.json` manifests, and bulk `PackChanged` firing. URL normalization (`www.github.com` → `github.com`) does not re-clone on startup; `:packupdate` updates `git remote origin`. |
| **`:helptags` needs `vimdoc` parser** | Requirement in 0.13 | Already satisfied (`vimdoc` is in `ensure_installed`). |
| **`stdpath("log")` moved** | Moved to `stdpath("state")/logs` | Only `nvim-tree.lua` uses it among kept plugins, and it calls `vim.fn.stdpath("log")` dynamically. |
| **`vim.lsp.*`, `vim.diagnostic.*`, `vim.treesitter.*`, `vim.filetype.get_option`, `vim.ui.open`, `jobstart(..., { term = true })`, `winborder`** | Compatible | Signatures unchanged; `client:supports_method(method, bufnr)` with integer `bufnr` remains supported. Minor enhancements: `vim.lsp.buf.format` respects `timeout_ms` with `async = true`, `definition` follows `'switchbuf'`, `code_action` filters diagnostics to cursor when `range == nil`. |

### Kept Plugins Compatibility (12 Installed Commits)

| Plugin | Pinned Commit | Min Nvim | Neovim 0.13 Status |
| :--- | :--- | :--- | :--- |
| `tokyonight.nvim` | `5909510` | >= 0.9 | **Compatible.** Zero deprecated/removed API hits. |
| `mini.nvim` | `98b42cd` | >= 0.10 | **Compatible.** Org renamed to `nvim-mini/mini.nvim` (URL updated). `mini.diff` calls `vim.diff()` (0.12 soft-deprecation, zero warning). |
| `lualine.nvim` | `221ce6b` | >= 0.7 | **Compatible.** Uses top-level `%=`, unaffected by 0.13 `%(...%)` scoping change. |
| `fzf-lua` | `ab9617d` | >= 0.9 | **Compatible.** Already guards `vim.uri.*` / `vim.F.*` renames. |
| `nvim-tree.lua` | `63b7330` | >= 0.10 | **Compatible with `dir.lua` guard.** Already handles `BufModifiedSet` removal on 0.13 via `OptionSet` (`modified`). Calls deprecated `nvim_win_set_width` (still works). `vim.g.loaded_nvim_dir_plugin = true` prevents `dir.lua` shadowing. |
| `nvim-treesitter` (`main`) | `5cd21b87` | >= 0.12 | **Compatible.** Run `:TSUpdate` after upgrading if parser ABI changes. |
| `nvim-ts-context-commentstring` | `6141a40` | >= 0.9.4 | **Compatible.** `enable_autocmd = false` + `vim.filetype.get_option` bypasses `setup_buffer()`'s deprecated `nvim_buf_get_option` call. |
| `nvim-lspconfig` | `06aa01dd` | >= 0.11.3 | **Compatible.** All 11 kept server configs exist; `pyright`/`texlab` call `vim.uri_from_bufnr` and `clangd` calls `vim.uri_to_fname` (deprecated in 0.13, still work). Legacy `:LspRestart` uses deprecated client helpers; built-in `:lsp restart` exists on 0.12+. |
| `mason.nvim` | `2a6940a` (`v2.3.1`) | >= 0.10 | **Compatible.** Zero deprecated/removed API hits. |
| `efmls-configs-nvim` | `f145a2e` | >= 0.11 | **Compatible.** Zero deprecated/removed API hits (no `lspconfig` dependency). |
| `blink.cmp` | `78336bc` (`v1.10.2`) | >= 0.10 | **Compatible (watch range pin).** Calls deprecated `nvim_win_set_width`/`height` (still work). **`vim.version.range("1.*")` matches `2.0.0-alpha.1` in `v0.12.2` and `v0.13`!** Check release notes before running `vim.pack.update()` if a `2.0.0-*` prerelease tag is published (2.0 refactors config/keymaps). |
| `vim-tmux-navigator` | `fb21785` | Vim/Nvim | **Compatible.** Zero deprecated/removed API hits. |

### Post-Upgrade Checklist (After Moving to Neovim 0.13)

1. Run `:packupdate` (or `vim.pack.update()`), watching `blink.cmp` so you do not unintentionally jump to a `2.0.0-*` prerelease under `vim.version.range("1.*")`.
2. Run `:TSUpdate` to rebuild parsers if needed.
3. Try `Q` (now native multi-cursor) and decide whether to keep it or restore macro replay from `:help news-0.13`.

---

## 7. Neovim Basics in 2 Minutes

### Key Notation & Source Tags

| Notation / Tag | Meaning |
| :--- | :--- |
| `<leader>` | **Spacebar** (`" "`). Press `Space`, release, then press the next key(s). |
| `<C-x>` / `<M-x>` | **Ctrl+x** / **Alt+x** |
| `<CR>` / `<Esc>` / `<S-Tab>` | **Enter** / **Escape** / **Shift+Tab** |
| **`[Custom]`** | Defined in `nvim-current/init.lua` |
| **`[Core Vim]`** | Built into Neovim/Vim by default |
| **`[Plugin Default]`** | Provided automatically by an installed plugin |

> [!TIP]
> **Key Hint Popup (`mini.clue`):** Press `Space` (`<leader>`), `g`, `[`, or `]` in Normal mode (or `<leader>` in Visual mode) and pause briefly to see available next keys.

### Modes & Basic File Commands

| Mode | Purpose | Enter | Leave |
| :--- | :--- | :--- | :--- |
| **Normal** | Moving, commands, deleting/copying | Default on startup | — |
| **Insert** | Typing code/text | `i`, `a`, `o` | `<Esc>` |
| **Visual** | Selecting text (`v` chars, `V` lines, `<C-v>` block) | `v`, `V`, `<C-v>` | `<Esc>` |
| **Command** | Ex commands (`:w`, `:q`, `:Mason`, etc.) | `:` | `<Esc>` or `<CR>` |
| **Terminal** | Interactive shell inside Neovim | `<leader>t` or `<leader>R` | `<Esc><Esc>` `[Custom]` |

Common commands from Normal mode `[Core Vim]`: `:w` (save), `:q` (quit window), `:wq` (save & quit), `:q!` (quit without saving), `u` (undo), `<C-r>` (redo; persistent across restarts via `undofile`).

---

## 8. General Movement & Editing Quirks

### Inverted `j` and `k` Keys `[Custom]`

| Key | Direction | Behavior |
| :--- | :--- | :--- |
| **`h`** | Left | Left `[Core Vim]` |
| **`k`** | **Down** | Down (visual line when wrapped; count-aware) `[Custom]` |
| **`j`** | **Up** | Up (visual line when wrapped; count-aware) `[Custom]` |
| **`l`** | Right | Right `[Core Vim]` |

> [!NOTE]
> Bare `j`/`k` are inverted (and `blink.cmp` uses `<C-k>` next / `<C-j>` prev), **but `vim-tmux-navigator` keeps standard directions**: `<C-j>` moves to the window **below** and `<C-k>` moves to the window **above**.

### Core Navigation `[Core Vim]`

`w` / `b` / `e` (word forward / back / end), `0` / `^` / `$` (line start / first non-blank / line end), `gg` / `G` (file top / bottom), `%` (matching bracket), `/text<CR>` & `?text<CR>` (smartcase search), `*` (search word under cursor).

### Centered Scrolling, Clipboard & Whitespace `[Custom]`

| Key | Mode | Action |
| :--- | :--- | :--- |
| `n` / `N` | Normal | Next / previous search match, centered |
| `<Esc>` | Normal | Clear search highlights (`:nohlsearch`) |
| `<C-d>` / `<C-u>` | Normal | Half-page down / up, centered |
| `J` | Normal | Join line below without moving cursor |
| `<leader>p` | Visual | Paste over selection without overwriting clipboard/yank register |
| `<leader>x` | Normal / Visual | Delete without copying to clipboard |
| `<` / `>` | Visual | Indent left / right and keep selection |
| `<leader>pa` | Normal | Copy full file path to system clipboard and print it |
| `<leader>ut` | Normal | Trim trailing whitespace (`MiniTrailspace.trim()`) |

System clipboard (`unnamedplus`), cursor-position restore (`BufReadPost`), and yank highlight (`TextYankPost`) are enabled automatically.

---

## 9. Windows, Buffers & Directory Traversal

| Key / Command | Action | Source |
| :--- | :--- | :--- |
| `<leader>sv` / `<leader>sh` | Vertical split (right) / horizontal split (below) | `[Custom]` |
| `<leader>wc` / `<leader>wo` | Close current window / close all other windows | `[Custom]` |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move left / down / up / right across Neovim windows & tmux panes | `[Custom]` |
| `<C-Up>` / `<C-Down>` / `<C-Left>` / `<C-Right>` | Resize window height / width by 2 cells | `[Custom]` |
| `<leader>bn` / `<leader>bp` | Next / previous buffer | `[Custom]` |
| `<leader>bd` | Delete buffer while keeping split layout (refuses modified buffers) | `[Custom]` |
| `<leader>fb` | Fuzzy-switch among open buffers | `[Custom]` |
| `<leader>e` | Toggle `nvim-tree` sidebar (width 35, dotfiles visible, `group_empty = true`) | `[Custom]` |
| `:ls` | List open buffers | `[Core Vim]` |

Inside `nvim-tree`: `<CR>` / `o` / `<2-LeftMouse>` opens files (or opens `.pdf` files in the OS default viewer `[Custom]`); `<C-v>`/`<C-x>` split; `a` create (end with `/` for folder); `r` rename; `d` delete; `x`/`c`/`p` cut/copy/paste; `-` parent dir; `R` refresh; `H` toggle dotfiles; `g?` help `[Plugin Default]`.

---

## 10. Fuzzy Finding Everything (`fzf-lua`)

| Key | Picker | What It Finds |
| :--- | :--- | :--- |
| `<leader>ff` | Files | Files in current project |
| `<leader>fg` | Live Grep | Regex/text search across project |
| `<leader>fb` | Buffers | Currently open buffers |
| `<leader>fh` | Help Tags | Neovim & plugin docs |
| `<leader>fx` / `<leader>fX` | Diagnostics | Current document / entire workspace diagnostics |
| `<leader>gd` | LSP Definitions | Jumps directly when only 1 match |
| `<leader>fr` / `<leader>ft` / `<leader>fi` | LSP References / Type Defs / Implementations | Symbol usages / type definitions / implementations |
| `<leader>fs` / `<leader>fw` | LSP Symbols | Document / workspace symbols |

Inside `fzf-lua` `[Plugin Default]`: `<C-n>`/`<C-p>` or arrows navigate; `<CR>` open; `<C-v>`/`<C-x>` open in split; `<Tab>` multi-select; `<C-q>` send to quickfix; `<Esc>` cancel.

---

## 11. Opening Terminals & Running Code

### Floating Terminal (`<leader>t`) `[Custom]`

- Press **`<leader>t`** in Normal mode to toggle an 80% centered floating terminal (reuses one buffer and shell session).
- Press **`<Esc><Esc>`** in Terminal mode to enter Terminal Normal mode (single `<Esc>` passes through to `zsh-vi-mode` / TUI apps).
- Press **`<C-q>`** (Terminal mode), **`<leader>t`** (Normal mode), or switch focus (`BufLeave`) to hide without killing the shell.
- Typing `exit` with exit status `0` automatically deletes the terminal buffer.

### Save & Run Current File (`<leader>R`) `[Custom]`

Saves (`:write`) and runs in a bottom horizontal split terminal (pauses with `Press Enter to close...` on Linux or `pause` on Windows):

| Filetype | Command |
| :--- | :--- |
| `python` | `python3 <file>` (`python <file>` on Windows) |
| `c` / `cpp` | `gcc` / `g++ <file> -o <out> && <out>` |
| `tex` / `plaintex` | Creates `<dir>/build/`, runs `pdflatex -interaction=nonstopmode -halt-on-error -output-directory=<build> <file>`, moves `<stem>.pdf` beside `.tex`, opens via `xdg-open` (`start` on Windows) |
| `rust` / `go` | `cargo run` / `go run <file>` |
| `javascript` / `lua` / `java` | `node <file>` / `lua <file>` / `javac <file> && java -cp <dir> <ClassName>` |

---

## 12. Writing, Parsing & Troubleshooting Code

### Completion (`blink.cmp`) `[Custom]`

Pulls from `lsp`, `path`, `buffer`, and `snippets` (with `signature.enabled = true`, `auto_show = true` in both Insert and Command modes — including Markdown).

| Key | Mode | Action |
| :--- | :--- | :--- |
| `<C-Space>` | `i`, `c` | Show / hide menu |
| `<C-k>` / `<Down>` / `<Tab>` | `i`, `c` | Next item (`<Tab>` also jumps forward in snippets in `i`) |
| `<C-j>` / `<Up>` / `<S-Tab>` | `i`, `c` | Previous item (`<S-Tab>` also jumps backward in snippets in `i`) |
| `<CR>` | `i`, `c` | Accept selected item (or fallback) |

### LSP Navigation & Diagnostics `[Custom]`

There is no DAP step-debugger plugin; rely on live diagnostics, hover/definition jumps, and `<leader>R` / `<leader>t` (`gdb`, `lldb`, `pytest`, `python -m pdb`).

| Key | Action |
| :--- | :--- |
| `K` | Hover docs / type signature |
| `<leader>gd` / `<leader>gD` / `<leader>gS` | Definition (FZF / native / vertical split) |
| `<leader>ca` / `<leader>rn` / `<leader>oi` | Code action / rename / organize imports + `efm` format |
| `<leader>d` / `<leader>D` | Cursor / line diagnostic float |
| `<leader>nd` / `<leader>pd` | Next / previous diagnostic |
| `<leader>q` / `<leader>ud` | Diagnostic location list / toggle diagnostics |

### Language Servers & `efm` Auto-Formatting on Save

Every real modifiable file buffer with `efm` attached is auto-formatted on `:w` (timeout 2000ms).

| Language | LSP | `efm` Linters / Formatters |
| :--- | :--- | :--- |
| C / C++ | `clangd` | `clang_format`, `cpplint` |
| Python | `pyright` | `ruff` (lint + format) |
| LaTeX | `texlab` | — |
| Go | — (`gopls` removed) | `gofumpt`, `go_revive` |
| Bash / Shell | `bashls` | `shellcheck`, `shfmt` |
| Dockerfile | `docker_language_server` | `hadolint` |
| YAML / JSON / JSONC | `yamlls`, `jsonls` | `fixjson` (`json`), `prettier_d` (`jsonc`) |
| JS / TS / React | `ts_ls` | `eslint_d`, `prettier_d` |
| HTML / CSS | — (`emmet`/`tailwindcss` removed) | `prettier_d` |
| Lua / Java | `lua_ls`, `jdtls` | `stylua` (`lua`) |

### Editing Helpers & Folding

- **Native commenting + context hook:** `gcc` (line), `gc` (motion/Visual) `[Core Vim]` with JSX/TSX/HTML awareness via `nvim-ts-context-commentstring`.
- **Kept `mini.*` editing modules `[Plugin Default]`:** `mini.ai` (smart text objects), `mini.move` (`<M-h/j/k/l>`), `mini.surround` (`sa`/`sd`/`sr`), `mini.pairs`, `mini.cursorword`, `mini.indentscope`, `mini.trailspace` (`<leader>ut` to trim), `mini.icons`, `mini.notify`, `mini.clue`.
- **Treesitter folding (21 parsers):** starts unfolded (`foldlevel = 99`); use `za` (toggle), `zc`/`zo` (close/open), `zM`/`zR` (all).

---

## 13. DevOps, Git, Sessions & PDFs

- **Git (`mini.diff` & `mini.git`):** `]h` / `[h` (next/prev hunk), `<leader>hp` (toggle inline diff overlay), `<leader>hs` (stage hunk via `ghgh`), `<leader>hb` (git blame/show at cursor) `[Custom]`.
- **DevOps configs:** `docker_language_server` + `hadolint`, `bashls` + `shellcheck` + `shfmt`, `yamlls`, `jsonls` + `fixjson`, and `<leader>t` + `<C-h/j/k/l>` for seamless tmux workflows.
- **Sessions (`mini.sessions`):** Launching `nvim` with no file arguments restores the saved session for `getcwd()` (paths sanitized for Windows/Linux). Exiting with no args saves the session (closing `nvim-tree` first) if at least one listed file buffer is open.
- **PDF auto-open:** Opening any `.pdf` via `:edit`, `fzf-lua`, or `nvim-tree` launches the OS default viewer (`vim.ui.open`) and removes the temporary buffer.
- **Text / Git commit wrapping:** `wrap`, `linebreak`, and `spell` are auto-enabled for `text` and `gitcommit` only (no longer auto-enabled for `markdown`).

---

## 14. Quick-Reference Cheat Sheet (`nvim-current/init.lua` Custom Keymaps)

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
| | `<leader>ut` | `n` | Trim trailing whitespace (`MiniTrailspace.trim()`) |
| **Windows / Splits** | `<leader>sv` / `<leader>sh` | `n` | Vertical / horizontal split |
| | `<leader>wc` / `<leader>wo` | `n` | Close current window / close other windows |
| | `<C-h/j/k/l>` | `n` | Navigate left / down / up / right (Neovim & tmux) |
| | `<C-Arrow>` | `n` | Resize current split |
| **Buffers / Files** | `<leader>bn` / `<leader>bp` | `n` | Next / previous buffer |
| | `<leader>bd` | `n` | Delete buffer (native layout-preserving helper) |
| | `<leader>e` | `n` | Toggle `nvim-tree` file explorer |
| **Fuzzy Find** | `<leader>ff` / `<leader>fg` | `n` | Find files / live grep |
| | `<leader>fb` / `<leader>fh` | `n` | Find open buffers / help tags |
| | `<leader>fx` / `<leader>fX` | `n` | Document / workspace diagnostics |
| **LSP & Diagnostics** | `K` | `n` | Hover documentation |
| | `<leader>gd` / `<leader>gD` / `<leader>gS` | `n` | Definition (FZF / native / vsplit) |
| | `<leader>fr` / `<leader>ft` / `<leader>fi` | `n` | References / type defs / implementations |
| | `<leader>fs` / `<leader>fw` | `n` | Document / workspace symbols |
| | `<leader>ca` / `<leader>rn` / `<leader>oi` | `n` | Code action / rename / organize imports + `efm` format |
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
