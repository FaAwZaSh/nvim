# Debloated `nvim-current` Configuration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a maximally debloated, redundancy-free copy of `init.lua` inside `nvim-current/` (with a pruned `nvim-pack-lock.json` and a full beginner-friendly `README.md` documenting all removed/added/changed features and Neovim 0.13 compatibility) without losing any retained functionality, while leaving root `init.lua` and installed plugins untouched.

**Architecture:** Start from root `init.lua` (1,161 lines), remove explicitly unused stacks (markdown plugins/settings, obsidian, jupyter/molten, rustaceanvim, gopls, vue/svelte/tailwindcss/emmet, c_sharp, melange-nvim), replace `mini.comment` and `mini.bufremove` with native Neovim 0.12 Lua equivalents, strip dead comments and default/duplicate code, apply targeted safety/consistency fixes plus small QoL helpers, and prune `nvim-pack-lock.json` to match. Research Neovim 0.13 breaking changes against primary sources (`docs/research/neovim-0.13-compatibility.md`) and incorporate verified findings into `nvim-current/init.lua` guardrails and `nvim-current/README.md`.

**Tech Stack:** Neovim `v0.12.2` (target upgrade audit: `v0.13`), Lua, `vim.pack`, `nvim-treesitter` (`main` branch), `blink.cmp` (`1.*`), `mini.nvim`, `nvim-lspconfig`, `mason.nvim`, `efmls-configs-nvim`, `fzf-lua`, `nvim-tree.lua`, `lualine.nvim`, `tokyonight.nvim`, `nvim-ts-context-commentstring`, `vim-tmux-navigator`.

**Spec:** Agreed via `/grill-me` interview in this conversation (see requirements summarized in Global Constraints below).

## Global Constraints

- Leave root `/home/faawzash/.config/nvim/init.lua`, root `nvim-pack-lock.json`, and installed plugins under `~/.local/share/nvim/site/pack/` completely untouched.
- Write exactly three deliverable files under `nvim-current/`: `nvim-current/init.lua`, `nvim-current/nvim-pack-lock.json`, and `nvim-current/README.md`. (Research notes live at `docs/research/neovim-0.13-compatibility.md`.)
- Keep full cross-platform support: Windows (`is_win`), WSL/Ubuntu, and Artix/Linux (`sep`, `pdflatex` move/open, `py`, `pause_cmd`, `project_session_name` sanitization).
- Remove unused plugins & stacks:
  - `melange-nvim` (dead comments + lockfile entry)
  - Markdown stack: `render-markdown.nvim`, `vim.opt.conceallevel = 2`, `efm` `markdown` (`prettier_d`), `blink.cmp` markdown `auto_show` suppression, `BufWritePre` markdown skip, `markdown` from the `wrap`/`linebreak`/`spell` autocmd. Keep `markdown` and `markdown_inline` treesitter parsers strictly for LSP hover (`K`) rendering, and keep `wrap`/`linebreak`/`spell` for `text` and `gitcommit`.
  - Obsidian stack: `obsidian.nvim`, `get_notes_path()`, `load_obsidian()`, `obsidian_cmd()`, markdown `once` autocmd, `<leader>nn/nf/ns/nt/nw`.
  - Jupyter stack: `jupytext.nvim`, `molten-nvim`, `nvim_venv_py` (`python3_host_prog`), `*.ipynb` autocmd, `PackChanged` `molten-nvim` handler, `vim.g.molten_*`, `<leader>mi/ml/mv/mr/md/mo`.
  - Rust & Go LSPs/plugins: `rustaceanvim`, `vim.g.rustaceanvim`, `gopls`. Keep `rust`/`go` treesitter parsers, `efm` `go` (`gofumpt`, `go_revive`), and `rust`/`go` entries in `<leader>R` (user only requested removing the LSPs/plugins).
  - Web framework extras & C#: `vue`, `svelte` (treesitter parsers + `efm` entries), `tailwindcss` (LSP config + enable), `emmet_language_server` (LSP config + enable), `c_sharp` (treesitter parser).
- Native replacements & `mini.nvim` modules:
  - Replace `mini.comment` with Neovim 0.12 native `gc`/`gcc` + `vim.filetype.get_option` override calling `ts_context_commentstring.internal.calculate_commentstring`.
  - Replace `mini.bufremove` with a small native Lua helper for `<leader>bd` that preserves window layout (switches alternate/listed buffer across windows showing the target buffer before deleting it, handling modified buffers cleanly without silent data loss).
  - Keep `mini.notify` and all other `mini.*` modules: `ai`, `move`, `surround`, `cursorword`, `indentscope`, `pairs`, `trailspace`, `icons`, `clue`, `sessions`, `diff`, `git`.
- Keymaps: preserve ALL remaining keymaps verbatim (including inverted `k` = down / `j` = up, `<leader>gD` vs `<leader>gd`, `<leader>d` vs `<leader>D`, `<leader>nd`/`<leader>pd`, `<C-h/j/k/l>` tmux navigation, `<C-k>`/`<C-j>` blink navigation). Only drop Obsidian (`<leader>n*`) and Molten (`<leader>m*`) keymaps.
- Fixes & small QoL helpers:
  - Reuse a single augroup for `FloatingTerminal` `BufLeave` instead of leaking `"FloatingTermLeave_" .. win` on every open.
  - Guard `vim.treesitter.language.get_lang(args.match)` against `nil` before passing to `vim.list_contains`, and guard `vim.treesitter.start(args.buf)` if needed.
  - Single-source `efm` `filetypes = vim.tbl_keys(languages)`.
  - Fix `<leader>oi` so its delayed `vim.lsp.buf.format` filters to `c.name == "efm"` (matching `BufWritePre`), guarding buffer validity with `vim.api.nvim_buf_is_valid(bufnr)`.
  - Add `<leader>ut` keymap (collision-free alongside `<leader>ud`) to trim trailing whitespace via `MiniTrailspace.trim()`.
- Apply verified Neovim 0.13 compatibility guardrails from [neovim-0.13-compatibility.md](file:///home/faawzash/.config/nvim/docs/research/neovim-0.13-compatibility.md):
  - Keep `if vim.hl.hl_op then vim.hl.hl_op() else vim.hl.on_yank() end` (`vim.hl.on_yank` is deprecated in 0.13).
  - Switch `buffer = ...` to `buf = ...` in `vim.keymap.set` (deprecated in 0.12) and `nvim_create_autocmd` (deprecated in 0.13) — verified compatible on v0.12.2 and v0.13.
  - Remove invalid `bufnr = bufnr` from `vim.lsp.buf.code_action({ ... })` in `<leader>oi` (silently ignored in both v0.12.2 and v0.13).
  - Fix `diffopt` duplicate entry: `vim.opt.diffopt:remove("linematch:40")` before `vim.opt.diffopt:append("linematch:60")`.
  - Remove redundant `vim.opt.termguicolors = true` (core TUI auto-detects 24-bit color in v0.12.2 and v0.13).
  - Set `vim.g.loaded_nvim_dir_plugin = true` so `nvim-tree.lua` is not shadowed by Neovim 0.13's `dir.lua` when opening directories (`nvim .`).
  - Note `blink.cmp`'s `vim.version.range("1.*")` matches `2.0.0-alpha.1` in v0.12.2 (document in README; tighten to `"=1.x"` or warn in upgrade guide without changing lockfile pin unless requested).
  - Keep `vim.treesitter.language.get_lang` nil guard and `enable_autocmd = false` + `vim.filetype.get_option` hook (bypasses deprecated `nvim_buf_get_option` in `nvim-ts-context-commentstring`).
- Redundancy cleanup:
  - Single `vim.pack.add({ ... })` call (with `tokyonight.nvim` first), normalizing `www.github.com` → `github.com` in both `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` (verified safe in v0.12.2 and v0.13 `vim.pack`), and updating `echasnovski/mini.nvim` → `nvim-mini/mini.nvim` (official renamed org URL; matches `nvim-pack-lock.json`).
  - Drop redundant default options (`backup = false`, `concealcursor = ""`, `ttimeoutlen = 50`, `wildmenu = true`, `termguicolors = true`) and redundant `noremap = true` on `vim.keymap.set`.
  - Clean `set_transparent()` / `diffopt` / `fzf-lua` local helper (`local function fzf(...)`) where it removes repetition without hurting readability.
  - Zero dead comments (`melange-nvim`, `update_focused_file`, obsolete `molten`/`obsidian` notes).
- `nvim-current/README.md`: Full beginner guide matching the structure and clarity of `nvim-config-5/how-to-basic.md` PLUS complete **Removed / Added / Changed** tables (plugins, LSPs, parsers, options, keymaps, helpers, line-count comparison) and a **Neovim 0.12.2 → 0.13 Upgrade Compatibility** section grounded in `docs/research/neovim-0.13-compatibility.md`.

## Review Focus

1. **Modified-buffer safety in native `<leader>bd`:** Running `<leader>bd` on a modified buffer must not silently discard unsaved changes (prompt or refuse with `vim.notify`), and on a normal buffer with splits it must replace the buffer in every window displaying it without closing any split.
2. **Last-buffer deletion:** Running `<leader>bd` when only one listed file buffer exists must create a fresh empty scratch/unlisted-safe buffer (`nvim_create_buf(true, false)`) instead of leaving an empty layout glitch or closing Neovim.
3. **Unknown filetypes / non-treesitter buffers:** Opening a buffer whose filetype has no treesitter language mapping (`get_lang` returns `nil`) must not raise a Lua error in the `TreeSitterConfig` `FileType` autocmd.
4. **Neovim 0.12 vs 0.13 API compatibility:** Any 0.13 guard (especially `vim.hl.hl_op` vs `vim.hl.on_yank`, `client:supports_method`, `vim.filetype.get_option` wrapping the previous `get_option`) must work cleanly on currently installed `v0.12.2` with zero Lua errors and without breaking `commentstring` lookup for non-treesitter filetypes.
5. **Keymap prefix collision check & `<leader>oi` buffer lifetime:** `<leader>ut` must not shadow any existing `<leader>` mapping (notably `<leader>t` must remain immediate with no timeout delay), and `<leader>oi` must not error if the user closes the buffer during the 50ms `defer_fn` window.

---

### Task 1: Consume Neovim 0.13 Primary-Source Research

**Files:**
- Read: `docs/research/neovim-0.13-compatibility.md` (produced by background research agent)

**Interfaces:**
- Produces: verified list of 0.13 breaking changes, deprecations, `vim.pack` URL matching behavior, `diffopt` `linematch` behavior, `vim.hl.hl_op` signature, `client:supports_method` signature, and plugin status for Tasks 2–4.

- [x] **Step 1: Verify `docs/research/neovim-0.13-compatibility.md` exists and answers every API & plugin item**
- [x] **Step 2: Record any needed adjustments (e.g. `www.github.com` vs `github.com`, `diffopt`, `vim.hl.hl_op` args, `supports_method` args, `mini.nvim` URL) before writing `nvim-current/init.lua`**

---

### Task 2: Write Debloated `nvim-current/init.lua` and Pruned `nvim-current/nvim-pack-lock.json`

**Files:**
- Create: `nvim-current/init.lua`
- Create: `nvim-current/nvim-pack-lock.json`
- Read (do NOT modify): `init.lua`, `nvim-pack-lock.json`

**Interfaces:**
- Produces:
  - `buf_delete_keep_layout(bufnr?: integer)` local helper bound to `<leader>bd`
  - `get_option` wrapper preserving prior `vim.filetype.get_option` and delegating `"commentstring"` to `require("ts_context_commentstring.internal").calculate_commentstring({ key = filetype })`
  - `FloatingTerminal()` reusing a single `FloatingTermLeave` augroup
  - Single-source `efm` config using `vim.tbl_keys(languages)`
  - `<leader>oi` organizing imports and formatting strictly via `efm` with buffer-validity guard
  - `<leader>ut` trimming trailing whitespace via `MiniTrailspace.trim()`
  - 12-entry `nvim-current/nvim-pack-lock.json` (drops `melange-nvim`, `obsidian.nvim`, `jupytext.nvim`, `molten-nvim`, `render-markdown.nvim`, `rustaceanvim`)

- [ ] **Step 1: Write `nvim-current/init.lua` applying every removal, replacement, cleanup, fix, QoL helper, and verified 0.13 guardrail from Global Constraints + Task 1**
- [ ] **Step 2: Write `nvim-current/nvim-pack-lock.json` keeping exact `rev`/`src`/`version` pins for the 12 retained plugins (matching URL normalization decided in Task 1)**
- [ ] **Step 3: Check `nvim-current/init.lua` for zero leftover references to removed stacks**

Run: `grep -niE 'melange|obsidian|jupytext|molten|render.markdown|rustacean|gopls|tailwindcss|emmet|c_sharp|vue|svelte|mini\.comment|mini\.bufremove|conceallevel|ipynb|nvim_venv_py|update_focused_file' nvim-current/init.lua || true`
Expected: No matches (except if intentionally mentioning `markdown`/`markdown_inline` in a comment for LSP hover, which doesn't match the pattern above).

---

### Task 3: Verify `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` (using `verification-before-completion`)

**Files:**
- Verify: `nvim-current/init.lua`, `nvim-current/nvim-pack-lock.json`
- Confirm untouched: `init.lua`, `nvim-pack-lock.json`

- [ ] **Step 1: Syntax-check Lua and validate JSON**

Run: `luac -p nvim-current/init.lua || nvim --headless -u NONE -c 'lua assert(loadfile("nvim-current/init.lua"))' -c 'qa!'; python3 -m json.tool nvim-current/nvim-pack-lock.json > /dev/null`
Expected: Exit code 0 with zero errors.

- [ ] **Step 2: Headless Neovim startup test with `nvim-current/init.lua` (isolated from live `init.lua`, using `XDG_CONFIG_HOME` or `-u nvim-current/init.lua` without modifying `~/.local/share/nvim/site/pack`)**

Verify zero startup errors (`v:errmsg == ""`), expected plugins/LSPs enabled (`lua_ls`, `pyright`, `bashls`, `ts_ls`, `clangd`, `jsonls`, `yamlls`, `docker_language_server`, `jdtls`, `texlab`, `efm`), removed LSPs/plugins absent, and expected options active.

- [ ] **Step 3: Functional headless unit tests covering all 5 Review Focus cases**
  - Test `<leader>bd` on a normal buffer with 2 splits (split count stays 2, buffer deleted), on the last listed buffer (creates replacement empty buffer without error), and on a modified buffer (does not discard unsaved changes).
  - Test `TreeSitterConfig` `FileType` autocmd on an unknown filetype (`get_lang` returns `nil`) — zero errors.
  - Test `vim.filetype.get_option("lua", "commentstring")` and fallback for a non-treesitter filetype — zero errors and returns valid commentstring.
  - Test `<leader>ut` trims trailing whitespace on a scratch buffer and verify `<leader>t` has no longer-prefix `<leader>t*` keymap.
  - Test `FloatingTerminal` open/close twice does not multiply `FloatingTermLeave*` augroups.
  - Test `<leader>oi` buffer-validity guard by deleting a buffer before deferred callback runs.
  - Test `TextYankPost` highlight helper runs without error on `v0.12.2`.

- [ ] **Step 4: Confirm root `init.lua` and root `nvim-pack-lock.json` are untouched (`git diff init.lua nvim-pack-lock.json`)**

---

### Task 4: Write `nvim-current/README.md`

**Files:**
- Create: `nvim-current/README.md`
- Read: `nvim-config-5/how-to-basic.md`, `docs/research/neovim-0.13-compatibility.md`, `nvim-current/init.lua`, `init.lua`

- [ ] **Step 1: Write `nvim-current/README.md` matching `nvim-config-5/how-to-basic.md`'s beginner-friendly structure, updated accurately to `nvim-current/init.lua`, PLUS:**
  - Exact line-count & plugin-count comparison (`init.lua` vs `nvim-current/init.lua`, 18 → 12 plugins, etc.)
  - Prerequisites & setup (cross-platform Linux/WSL/Windows, `tree-sitter-cli`, `mason.nvim`, formatters/linters, Nerd Font)
  - Complete **What Was Removed** table (plugins, `mini.*` modules, LSPs, `efm` tools, treesitter parsers, options, autocmds, keymaps, dead code/comments — noting explicitly that `rust`/`go` treesitter parsers, `efm` `go`, and `rust`/`go` `<leader>R` runners were kept since only LSPs/plugins were dropped, and `markdown`/`markdown_inline` parsers were kept strictly for LSP hover)
  - Complete **What Was Added** table (native `<leader>bd` helper, native `vim.filetype.get_option` commenting hook, `<leader>ut` trim trailing whitespace, safety guards, 0.13 compatibility guardrails)
  - Complete **What Was Changed / Simplified** table (single `vim.pack.add`, single-source `efm` `filetypes`, `<leader>oi` `efm` filter, `FloatingTerminal` reused augroup, dropped redundant `noremap` & default options, `fzf` helper, `diffopt` fix if applicable, URL normalization if applicable)
  - **Neovim 0.12.2 → 0.13 Upgrade Compatibility** section citing verified primary sources from `docs/research/neovim-0.13-compatibility.md` (covering core APIs, `Q` multi-cursor change, `dir.lua`, `vim.pack` upgrades, every kept plugin's compatibility, and any recommended pre-upgrade actions)
  - Updated quick-reference keymap cheat sheet (reflecting zero Obsidian/Molten maps and new `<leader>ut`)

- [ ] **Step 2: Cross-check every keymap, plugin name, LSP name, parser count, and line count in `nvim-current/README.md` against `nvim-current/init.lua` and `init.lua`**

Run a verification script/command comparing counts and keymaps so zero stale documentation slips in (e.g., no stray mentions of Obsidian/Molten/rustaceanvim/gopls as active features).

---

### Task 5: Final Verification & Summary

- [ ] **Step 1: Verify `git status` shows only expected files (`nvim-current/init.lua`, `nvim-current/nvim-pack-lock.json`, `nvim-current/README.md`, `docs/superpowers/plans/2026-12-22-debloat-nvim-current.md`, `docs/research/neovim-0.13-compatibility.md`, plus pre-existing untracked `nvim-config-6/`)**
- [ ] **Step 2: Present concise summary with clickable `file://` links, verification evidence, and the headline answer to "will updating nvim to the next version break any utilities?"**
