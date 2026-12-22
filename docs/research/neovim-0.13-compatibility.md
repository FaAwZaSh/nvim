# Neovim v0.12.2 → v0.13 Upgrade Compatibility Research

**Date:** 2026-12-22  
**Installed Neovim:** `v0.12.2` (`VIMRUNTIME=/opt/nvim-linux-x86_64/share/nvim/runtime`)  
**Target Release Audited:** Neovim `release-0.13` (`v0.13.1`, verified via `CMakeLists.txt`) plus relevant `master` (`v0.14.0-dev`) docs  
**Config Audited:** Planned debloated `nvim-current/init.lua` (derived from [init.lua](file:///home/faawzash/.config/nvim/init.lua), 12 kept plugins, 11 kept LSPs including `efm`)

> **Headline verdict:** **No hard breakage** prevents upgrading from `v0.12.2` to `v0.13.x` for any core utility or kept plugin in `nvim-current/init.lua`. The only **removed** feature relevant to the plugin set is `BufModifiedSet` (already guarded by `nvim-tree.lua` via `vim.fn.has("nvim-0.13")`). However, there are **several deprecations**, **two pre-existing bugs/quirks already present on v0.12.2**, and **a few notable UX/behavior changes** (including `nvim-tree.lua` vs `dir.lua`, `Q` multicursor, and `blink.cmp`'s `1.*` range matching `2.0.0-alpha.1`) worth addressing in `nvim-current/init.lua` and documenting in `nvim-current/README.md`.

---

## Primary Sources

- Neovim `release-0.13` (`v0.13.1`):
  - `CMakeLists.txt`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/CMakeLists.txt` (`NVIM_VERSION_MAJOR 0`, `MINOR 13`, `PATCH 1`)
  - `runtime/doc/news.txt` (identical to `master/runtime/doc/news-0.13.txt`): `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/doc/news.txt`
  - `runtime/doc/deprecated.txt`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/doc/deprecated.txt`
  - `runtime/lua/vim/hl.lua`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/lua/vim/hl.lua`
  - `runtime/lua/vim/pack.lua`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/lua/vim/pack.lua`
  - `runtime/lua/vim/lsp/buf.lua`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/lua/vim/lsp/buf.lua`
  - `runtime/plugin/dir.lua`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/plugin/dir.lua`
  - `runtime/doc/options.txt`: `https://raw.githubusercontent.com/neovim/neovim/release-0.13/runtime/doc/options.txt`
- Neovim `master` (`v0.14.0-dev`, also checked for upcoming removals / `news-0.13.txt` parity):
  - `runtime/doc/news-0.13.txt`: `https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/news-0.13.txt`
  - `runtime/doc/news-0.12.txt`: `https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/news-0.12.txt`
  - `runtime/doc/deprecated.txt`: `https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/deprecated.txt`
  - `runtime/lua/vim/keymap.lua`, `vim/lsp.lua`, `vim/lsp/client.lua`, `vim/lsp/buf.lua`, `vim/diagnostic.lua`, `vim/diagnostic/_config.lua`, `vim/treesitter.lua`, `vim/treesitter/language.lua`, `vim/filetype.lua`, `vim/ui.lua`, `vim/_comment.lua`
  - `runtime/doc/autocmd.txt`, `runtime/doc/vimfn.txt`, `runtime/doc/options.txt`
  - `src/nvim/diff.c`, `src/nvim/api/autocmd.c`
- Local Neovim `v0.12.2` runtime files under `/opt/nvim-linux-x86_64/share/nvim/runtime/` and headless checks (`nvim --clean --headless`).
- Installed plugin repositories under `/home/faawzash/.local/share/nvim/site/pack/core/opt/` and upstream GitHub READMEs/source trees.

---

## 1. Pre-Existing Bugs & Deprecations Already Present in `init.lua` (v0.12.2 & v0.13)

| Item | Location in root `init.lua` | Status on v0.12.2 | Status on v0.13 | Finding & Primary Source | Action for `nvim-current/init.lua` |
| --- | --- | --- | --- | --- | --- |
| `vim.lsp.buf.code_action({ ..., bufnr = bufnr })` | [init.lua#L815-L819](file:///home/faawzash/.config/nvim/init.lua#L815-L819) | **Bug (silently ignored)** | **Bug (silently ignored)** | `vim.lsp.buf.code_action.Opts` only accepts `context`, `filter`, `apply`, `range` — **no `bufnr` field**. Both `v0.12.2` (`runtime/lua/vim/lsp/buf.lua:1350-1366`) and `release-0.13` (`runtime/lua/vim/lsp/buf.lua:1392-1406`) unconditionally read `local bufnr = api.nvim_get_current_buf()`. | Remove the dead `bufnr = bufnr` key from the `code_action` call. |
| `vim.opt.diffopt:append("linematch:60")` | [init.lua#L111](file:///home/faawzash/.config/nvim/init.lua#L111) | **Duplicates entry** | **Duplicates entry** | Default `'diffopt'` in both v0.12.2 (verified via `nvim --clean --headless`) and `release-0.13` (`runtime/doc/options.txt:2267`) is `"internal,filler,closeoff,indent-heuristic,inline:char,linematch:40"`. Calling `:append("linematch:60")` produces `"internal,filler,closeoff,indent-heuristic,inline:char,linematch:40,linematch:60"`. `src/nvim/diff.c:2761` reads `v->linematch` from `opt_keyset(p_dip, kOptDiffopt, NULL)`. | Use `vim.opt.diffopt:remove("linematch:40")` then `vim.opt.diffopt:append("linematch:60")` (or `gsub("linematch:%d+", "linematch:60")`) so only `linematch:60` is present. |
| `vim.keymap.set(..., { buffer = bufnr })` | [init.lua#L542](file:///home/faawzash/.config/nvim/init.lua#L542), [init.lua#L765](file:///home/faawzash/.config/nvim/init.lua#L765) | **Deprecated in 0.12** | Soft-deprecate target (removal 0.15) | `deprecated.txt` (`*deprecated-0.12*`): `"buffer"` in `vim.keymap.set.Opts` and `vim.keymap.del.Opts` was renamed to `"buf"`. Both local `0.12.2` (`runtime/lua/vim/keymap.lua:89-94`) and `master` (`runtime/lua/vim/keymap.lua:100-105`) carry `-- TODO(skewb1k): soft-deprecate 'buffer' option in 0.13, remove in 0.15.` | Switch `buffer = bufnr` to `buf = bufnr` (also drop redundant `noremap = true`). |
| `nvim_create_autocmd(..., { buffer = ... })` | [init.lua#L1086](file:///home/faawzash/.config/nvim/init.lua#L1086) (plus L488/L490 in removed Obsidian) | Still accepted | **Deprecated in 0.13** | `news-0.13.txt` and `deprecated.txt` (`*deprecated-0.13*`): `"buffer"` was renamed to `"buf"` in `nvim_create_autocmd()`, `nvim_get_autocmds()`, `nvim_exec_autocmds()`, and `nvim_clear_autocmds()`. Old name `"buffer"` is still accepted in 0.13 for backwards compatibility (`src/nvim/api/autocmd.c:150-156`). | Switch `buffer = terminal_state.buf` to `buf = terminal_state.buf` (supported in both v0.12.2 and v0.13). |
| `vim.opt.termguicolors = true` | [init.lua#L1](file:///home/faawzash/.config/nvim/init.lua#L1) | Redundant when TUI supports 24-bit color | Redundant when TUI supports 24-bit color | Both v0.12.2 (`runtime/doc/options.txt:6799-6807`) and `release-0.13` (`runtime/doc/options.txt:6992-7000`) state: *"Nvim will automatically attempt to determine if the host terminal supports 24-bit color and will enable this option if it does (unless explicitly disabled by the user)."* (Note: `--headless` reports `false` because no host terminal exists.) | Optional to keep (harmless) or remove if relying on auto-detection. |
| `vim.version.range("1.*")` for `blink.cmp` | [init.lua#L334](file:///home/faawzash/.config/nvim/init.lua#L334), [nvim-pack-lock.json#L5](file:///home/faawzash/.config/nvim/nvim-pack-lock.json#L5) | Matches prerelease `2.0.0-alpha.1` | Matches prerelease `2.0.0-alpha.1` | Tested in v0.12.2 headless: `tostring(vim.version.range("1.*"))` is `"1.0.0 - 2.0.0"`, `r:has("1.10.2")` is `true`, `r:has("2.0.0")` is `false`, **`r:has("2.0.0-alpha.1")` is `true`**. | Keep `1.*` if pinning current lockfile rev, or be aware when running `vim.pack.update()` if `blink.cmp` publishes a `2.0.0-*` prerelease tag (document in README). |

---

## 2. Core API Audit (Kept Sections of `init.lua`)

| API / Option / Event | Location in root `init.lua` | v0.12.2 → v0.13 Status | Verified Details & Source |
| --- | --- | --- | --- |
| `vim.pack.add` | L19, L320-L343 | **OK** (enhanced) | Signature `M.add(specs, opts)` unchanged (`local pack.lua:1000`, `master/pack.lua:1229`). New in 0.13: `'packlockfile'` option (`default "$XDG_CONFIG_HOME/nvim/nvim-pack-lock.json"`), `:packupdate` / `:packdel` commands, `pkg.json` manifest support (`vim.pack-manifest`), `vim.pack.get()` pending update rev & fetch (`news-0.13.txt`). |
| `PackChanged` | L301-L318 | **OK** (minor timing note) | Event data keys `{ active, kind, spec, path }` unchanged (`local pack.lua:482-486`, `master/pack.lua:666-670`). Note: in 0.13 `trigger_events` runs in bulk (all `PackChangedPre`, then actions, then all `PackChanged`) rather than per-plugin sequentially (`master/pack.lua:198-201, 666-670`). Handler in `init.lua` (`TSUpdate` on `nvim-treesitter` `update`) is unaffected. |
| `vim.pack` URL matching (`www.github.com` vs `github.com`) | L321, L323, L324, L330 | **Safe to normalize** | Currently 4 kept plugins use `https://www.github.com/...` in both `init.lua` and git `origin` remotes (`mini.nvim`, `fzf-lua`, `nvim-lspconfig`, `nvim-tree.lua`). Although the `M.add()` docstring says it deletes on `src` mismatch, the actual code in **both** v0.12.2 (`pack.lua:414-417, 1000-1046`) and `release-0.13` (`pack.lua:517-521, 1229-1275`) checks `installed = plugin_lock.plugins[name] ~= nil` and does **not** re-clone on startup. Only `M.update()` checks `l_data.src ~= p.spec.src` and runs `git remote set-url origin <spec.src>` and updates the lockfile (`local pack.lua:1280-1284`, `release-0.13/pack.lua:1536-1540`). Same-call duplicate entries with differing `src` DO error (`spec_ref.src ~= spec.src`, `release-0.13/pack.lua:544`). Normalizing `www.github.com` → `github.com` in both `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` is safe and clean. |
| `vim.hl.hl_op` vs `vim.hl.on_yank` | L255-L263 | **OK (already guarded)** | `vim.hl.on_yank()` is **deprecated in 0.13** (`vim.deprecate('vim.hl.on_yank', 'vim.hl.hl_op', '0.14')`, `release-0.13/runtime/lua/vim/hl.lua:232-233`). `vim.hl.hl_op(opts)` (`release-0.13/runtime/lua/vim/hl.lua:183-228`) accepts identical optional fields: `event` (default `vim.v.event`), `higroup` (`"IncSearch"`), `on_macro` (`false`), `on_visual` (`true`), `priority` (`vim.hl.priorities.user`), `timeout` (`150`), and supports `operator` `'y'`, `'p'`, `'P'` (for `TextYankPost` and `TextPutPost`) plus multicursor cascading via `vim.v.cascading`. Existing `if vim.hl.hl_op then vim.hl.hl_op() else vim.hl.on_yank() end` works cleanly on both 0.12.2 and 0.13. (`vim.hl.hl_op` does not exist on v0.12.2 — verified headless.) |
| `vim.lsp.config` / `vim.lsp.enable` / `vim.lsp.get_clients` | L854-L1017, L234 | **OK** (minor behavior enhancement) | Signatures unchanged (`master/runtime/lua/vim/lsp.lua:331, 626, 1153`; `local lsp.lua:603, 1134`). New in 0.13: string-array `cmd` uses `root_dir` as default cwd; `client.attached_buffers[buf]` stores `languageId` string instead of boolean (`news-0.13.txt`). |
| `vim.lsp.buf.format` | L243-L250, L821 | **OK** (enhanced) | Signature unchanged (`master/lsp/buf.lua:637`, `local lsp/buf.lua:610`). New in 0.13: explicit `timeout_ms` is now respected with `async = true` (per client; `news-0.13.txt`). Sync formatting default timeout remains 1000ms. |
| `vim.lsp.formatexpr` | (default/implicit) | **OK** (enhanced) | New in 0.13: falls back to `textDocument/formatting` if formatting the whole buffer and the server lacks `textDocument/rangeFormatting` (`master/lsp.lua:1422`, `news-0.13.txt`). |
| `vim.lsp.buf.code_action` | L778, L815-L819 | **OK**, except `opts.bufnr` bug | Signature unchanged (`release-0.13/lsp/buf.lua:1392`). See §1: `opts.bufnr` is ignored in both 0.12.2 and 0.13. New in 0.13: when `range == nil`, filters diagnostics to those containing the cursor (`master/lsp/buf.lua:1452-1456`). |
| `vim.lsp.buf.definition` | L771, L775 | **OK** (behavior tweak) | Signature unchanged (`master/lsp/buf.lua:387`). New in 0.13: follows `'switchbuf'`, supports arbitrary positions, removed `reuse_win` option (`news-0.13.txt`; not used by `init.lua`). |
| `vim.lsp.buf.rename` | L779 | **OK** | Signature `M.rename(new_name, opts)` unchanged (`master/lsp/buf.lua:780`). |
| `vim.lsp.buf.hover` | L795 | **OK** | Signature `M.hover(config)` unchanged (`master/lsp/buf.lua:81`). Converted float windows (e.g. `CTRL-W H`) are no longer auto-closed (`news-0.13.txt`). |
| `client:supports_method("textDocument/codeAction", bufnr)` | L813 | **OK** | Signature `Client:supports_method(method, bufnr)` takes `bufnr? integer` as the 2nd argument in **both** v0.12.2 (`local lsp/client.lua:1200`) and `master` (`lsp/client.lua:1266`). Only passing a table `{ bufnr = ... }` is deprecated (lines 1201-1205 / 1267-1271). Passing integer `bufnr` is fully supported and used for dynamic registration checks. |
| `vim.diagnostic.config` | L734-L754 | **OK** | All keys used (`virtual_text`, `signs.text`, `underline`, `update_in_insert`, `severity_sort`, `float`) remain valid (`master/lua/vim/diagnostic/_config.lua:16-28`). 0.13 breaking change only affects `status.format` table mapping and `current_line` timing (`CursorHold`), neither used in `init.lua`. |
| `vim.diagnostic.enable` / `is_enabled` | L174 | **OK** | Signatures `M.enable(enable, filter)` and `M.is_enabled(filter)` unchanged (`master/lua/vim/diagnostic.lua:708, 929`). (Legacy 0.10 signature and `disable()`/`is_disabled()` were already removed in 0.12.) |
| `vim.diagnostic.open_float` | L781-L786 | **OK** | Signature `M.open_float(opts, ...)` unchanged (`master/lua/vim/diagnostic.lua:747`). |
| `vim.diagnostic.jump` | L787-L793 | **OK** | Signature `M.jump(opts)` unchanged (`master/lua/vim/diagnostic.lua:638`). (`{ count = ±1 }` does not use deprecated `float` or `cursor_position` keys.) |
| `vim.diagnostic.setloclist` | L830 | **OK** | Signature `M.setloclist(opts)` unchanged (`master/lua/vim/diagnostic.lua:915`). |
| `vim.treesitter.foldexpr()` | L103 | **OK** | Signature `M.foldexpr(lnum)` unchanged (`master/lua/vim/treesitter.lua:581`, `local:500`). |
| `vim.treesitter.start` | L397 | **OK** | Signature `M.start(buf, lang)` unchanged (`master/lua/vim/treesitter.lua:520`, `local:439`). Guarding `get_lang` against `nil` (empty filetype) is still good practice because `get_lang("")` returns `nil` (`language.lua:37-39`). |
| `vim.treesitter.language.get_lang` | L396 | **OK** | Implementation identical between v0.12.2 and `master` (`language.lua:36-46`). |
| `vim.filetype.get_option` | Planned native comment hook | **OK** | Signature `M.get_option(filetype, option)` unchanged (`master/lua/vim/filetype.lua:3407`, `local:3329`). Built-in `vim/_comment.lua:50` still calls `vim.filetype.get_option(ft, 'commentstring')`. |
| `vim.ui.open` | L206, L533 | **OK** | Signature `M.open(path, opt)` unchanged (`master/lua/vim/ui.lua:183`, `local:153`). 0.13 improves URI check via `vim.uri.parse` and escapes `cmd.exe` special chars on Windows. |
| `vim.fn.jobstart(..., { term = true })` | L1077 | **OK** | Still supported and documented (`master/runtime/doc/vimfn.txt:5879-5895`). Note: `termopen()` was deprecated in 0.11 in favor of `jobstart(..., { term = true })`. |
| `TermClose` / `TermOpen` | L1023, L1032 | **OK** | Both events and `v:event.status` unchanged (`master/runtime/doc/autocmd.txt:1300-1319`). |
| `vim.o.winborder` | L756 | **OK** | Global string option, default `""`, `"rounded"` remains valid (`release-0.13/runtime/doc/options.txt:7722-7737`). |
| `vim.opt.diffopt:append("linematch:60")` | L111 | **Quirk (see §1)** | Appending duplicates `linematch:40,linematch:60`. Replace instead of append. |
| `vim.opt.termguicolors` | L1 | **Redundant (see §1)** | Auto-detected by core TUI in both v0.12.2 and v0.13 (`options.txt`). |

---

## 3. Notable Neovim 0.13 UX & Behavior Changes

- **Native multi-cursor replaces `Q` / `v_Q` (`news-0.13.txt`):** `Q` and Visual `Q` now toggle/add multi-cursors instead of replaying the last recorded register (`q=`/`'follow'`, `CTRL-L` clears, `gQ` restores, `zq` places cursors on motion targets). `init.lua` does not remap `Q`, so `Q` behavior will change on upgrade. `news-0.13.txt` provides the exact Lua snippet to restore macro replay if desired.
- **`dir.lua` replaces `netrw` for directory buffers (`release-0.13/runtime/plugin/dir.lua`):** Opening a local directory creates a `filetype=directory` buffer handled by the `nvim.dir` augroup (guarded by `vim.g.loaded_nvim_dir_plugin`). See `nvim-tree.lua` below — **potential conflict if opening a directory directly (`nvim .`)**.
- **`:helptags` requires `vimdoc` treesitter parser (`news-0.13.txt`):** `nvim-current/init.lua` retains `vimdoc` in `ensure_installed`, so this requirement is already satisfied.
- **`vim.pack` additions (`news-0.13.txt`):** New `:packupdate` and `:packdel` commands, `'packlockfile'` global option (default `$XDG_CONFIG_HOME/nvim/nvim-pack-lock.json`), and `pkg.json` manifest support.
- **`stdpath("log")` moved to `stdpath("state")/logs` (`news-0.13.txt`):** Affects any plugin using `stdpath("log")` (only `nvim-tree.lua/lua/nvim-tree/log.lua:119` among kept plugins, which dynamically calls `vim.fn.stdpath("log")` so it adapts automatically).
- **Other breaking changes NOT affecting `nvim-current/init.lua`:** `vim.opt` chaining removed (`init.lua` uses `:append()`), `vim.o`/`vim.opt` expand `~` and env vars (no literal `~`/`$` option strings set), `vim.fs.find()` `type` matches symlinks as `"link"` unless `follow = true`, `ctxget()`/`ctxpop()`/`ctxpush()`/`ctxset()`/`ctxsize()` removed, `nvim -ll` removed, `BufModifiedSet` removed (handled by `nvim-tree.lua`), `statusline` `%=`/`%<` scoped inside `%(...%)` item groups, `FloatBorder`/`FloatTitle`/`FloatFooter` combine with window-local `Normal` bg (transparent `Normal` / `FloatBorder` in `set_transparent()` stays transparent), `hit-enter` prompt processes events without blocking, `undo` restores cursor position, `v_al`/`v_il` text objects added, `:diffget`/`:diffput` dot-repeatable.

---

## 4. Compatibility Audit of the 12 Kept Plugins

All versions below are the currently installed commits under `/home/faawzash/.local/share/nvim/site/pack/core/opt/`.

| Plugin | Installed Commit (Date) | Current Remote | Min Nvim | Neovim 0.13 Status & Findings |
| --- | --- | --- | --- | --- |
| `tokyonight.nvim` | `5909510` (2026-12-16) | `github.com/folke/tokyonight.nvim` | >= 0.9 | **Compatible.** Zero hits for 0.13 deprecated/removed APIs. |
| `mini.nvim` | `98b42cd` (2026-12-06) | `www.github.com/echasnovski/mini.nvim` | >= 0.10 | **Compatible (org renamed).** Upstream moved from `echasnovski/mini.nvim` to **`nvim-mini/mini.nvim`** (GitHub redirects automatically; README recommends updating URL to `https://github.com/nvim-mini/mini.nvim`). Already supports 0.13 multicursor, `hl_op`, and `vim.uri` guards. *Minor note:* kept module `mini.diff` (`lua/mini/diff.lua:1317, 1508`, also on upstream `main`) calls `vim.diff()` (deprecated in 0.12, soft-wrapped by `vim.text.diff()` — zero runtime warning on 0.12.2/0.13). Other kept modules (`ai`, `move`, `surround`, `cursorword`, `indentscope`, `pairs`, `trailspace`, `icons`, `clue`, `sessions`, `git`, `notify`) had zero deprecated/removed hits. |
| `lualine.nvim` | `221ce6b` (2026-05-31) | `github.com/nvim-lualine/lualine.nvim` | >= 0.7 | **Compatible.** Zero hits for 0.13 deprecated/removed APIs. Uses top-level `%=` (`lua/lualine.lua:172, 184`), not inside `%(...%)` item groups, so the 0.13 item-group scoping change does not break standard layouts. |
| `fzf-lua` | `ab9617d` (2026-12-04) | `www.github.com/ibhagwan/fzf-lua` | >= 0.9 | **Compatible.** Already guards `vim.nonnil`/`vim.F.if_nil`, `vim.npcall`/`vim.F.npcall`, and `vim.uri.*`/`vim.uri_*` (`utils.lua:2163-2169`, `previewer/codeaction.lua:49-51`, `providers/lsp.lua:93-95`). Safe to normalize URL to `github.com`. |
| `nvim-tree.lua` | `63b7330` (2026-12-04) | `www.github.com/nvim-tree/nvim-tree.lua` | >= 0.10 | **Compatible with one caveat (`dir.lua`).** Already handles `BufModifiedSet` removal on 0.13 using `OptionSet` with `pattern = "modified"` (`lua/nvim-tree/explorer/init.lua:191-208`). Calls `nvim_win_set_width` (`lua/nvim-tree/view.lua:301`, deprecated in 0.13, still works). **Caveat:** `manage_netrw()` (`lua/nvim-tree/config.lua:534-543`, unchanged on upstream `master`) clears `FileExplorer *` and sets `g:loaded_netrw = 1` / `g:loaded_netrwPlugin = 1`, but does **not** set `vim.g.loaded_nvim_dir_plugin = true` or clear the `nvim.dir` augroup introduced by `release-0.13/runtime/plugin/dir.lua`. If you open directories directly (e.g., `nvim .`) on 0.13 and want `nvim-tree` rather than `dir.lua` to handle them, set `vim.g.loaded_nvim_dir_plugin = true` before startup (or monitor upstream). |
| `nvim-treesitter` (`main`) | `5cd21b87` (2026-12-05) | `github.com/nvim-treesitter/nvim-treesitter` | >= 0.12 | **Compatible.** Zero hits for 0.13 deprecated/removed APIs. Run `:TSUpdate` after upgrading Neovim if parser ABI changes. |
| `nvim-ts-context-commentstring` | `6141a40` (2026-04-04) | `github.com/JoosepAlviste/nvim-ts-context-commentstring` | >= 0.9.4 | **Compatible.** `lua/ts_context_commentstring/internal.lua:17` calls `api.nvim_buf_get_option` (deprecated in 0.10), but only inside `setup_buffer()`, which is bypassed when `enable_autocmd = false` and `calculate_commentstring()` is called from `vim.filetype.get_option`. |
| `nvim-lspconfig` | `06aa01dd` (2026-12-02) | `www.github.com/neovim/nvim-lspconfig` | >= 0.11.3 | **Compatible (minor 0.13 deprecations in 3 server configs).** See §5 below. Safe to normalize URL to `github.com`. |
| `mason.nvim` | `2a6940a` (2026-06-11, `v2.3.1`) | `github.com/mason-org/mason.nvim` | >= 0.10 | **Compatible.** Zero hits for 0.13 deprecated/removed APIs in installed source. Upstream tracks optional 0.13 updates such as `:MasonLog` vs native `:log`. |
| `efmls-configs-nvim` | `f145a2e` (2026-08-31) | `github.com/creativenull/efmls-configs-nvim` | >= 0.11 (no lspconfig dep) | **Compatible.** Zero hits for 0.13 deprecated/removed APIs. |
| `blink.cmp` | `78336bc` (2026-04-04, `v1.10.2`) | `github.com/saghen/blink.cmp` | >= 0.10 | **Compatible (minor deprecation + range caveat).** `lua/blink/cmp/lib/window/init.lua:172, 176, 307, 317` calls `nvim_win_set_width`/`nvim_win_set_height` (deprecated in 0.13, still present). Upstream `1.10.x` is the final 1.x line; `2.0` is in development (requires Nvim 0.12+ and refactors config/keymaps). Note `vim.version.range("1.*")` matches `2.0.0-alpha.1` (see §1). Upstream also tracks minor 0.13 multi-cursor insert-mode edge cases. |
| `vim-tmux-navigator` | `fb21785` (2026-11-18) | `github.com/christoomey/vim-tmux-navigator` | Vim/Nvim | **Compatible.** Zero hits for 0.12/0.13 deprecated/removed APIs. |

---

## 5. `nvim-lspconfig` Server Definitions Check

All 11 kept LSP configs (plus removed `tailwindcss`, `gopls`, `emmet_language_server` for completeness) exist under `/home/faawzash/.local/share/nvim/site/pack/core/opt/nvim-lspconfig/lsp/`:

- **`lsp/jdtls.lua`**: Exists and matches upstream `master`. Uses `vim.lsp.rpc.start` with `root_markers` nested for `nvim-0.11.3+`. Zero deprecated API calls.
- **`lsp/docker_language_server.lua`**: Exists and matches upstream `master`. Simple config (`cmd = { 'docker-language-server', 'start', '--stdio' }`, `filetypes`, `get_language_id`, `root_markers`). Zero deprecated API calls.
- **Other kept configs (`lua_ls`, `pyright`, `bashls`, `ts_ls`, `clangd`, `jsonls`, `yamlls`, `texlab`, `efm`)**: All exist.
  - `lsp/pyright.lua:65` and `lsp/texlab.lua:74, 124` call `vim.uri_from_bufnr` (deprecated in 0.13 → `vim.uri.from_buf`; still works in 0.13).
  - `lsp/clangd.lua:31` calls `vim.uri_to_fname` (deprecated in 0.13 → `vim.uri.to_fname`; still works in 0.13).
  - `lsp/clangd.lua:18, 38` uses `client:supports_method(method_name)` (current method syntax).
- **`util.insert_package_json`**: Present at `lua/lspconfig/util.lua:102` (delegates to `M.root_markers_with_field`). Only used by `tailwindcss`, which is removed in `nvim-current/init.lua`.
- **Legacy `plugin/lspconfig.lua` note**: `:LspRestart` (lines 231-245) calls deprecated `client.stop()` / `client.is_stopped()` / `lsp.get_buffers_by_client_id()` and checks `vim.tbl_count(client.attached_buffers) > 0` (safe despite boolean → string value change in 0.13). Built-in `:lsp enable` / `:lsp restart` exist on Nvim 0.12+.

---

## 6. Recommended Guardrails & Actions

1. **In `nvim-current/init.lua`:**
   - Remove ignored `bufnr = bufnr` from `vim.lsp.buf.code_action({ ... })`.
   - Fix `diffopt` to replace `linematch:40` instead of duplicating it (`:remove("linematch:40")` + `:append("linematch:60")`).
   - Use `buf = ...` instead of `buffer = ...` in `vim.keymap.set` and `nvim_create_autocmd` (works on both v0.12.2 and v0.13).
   - Keep `if vim.hl.hl_op then vim.hl.hl_op() else vim.hl.on_yank() end` (safe across v0.12.2 and v0.13; optionally add `TextPutPost` later if wanted).
   - Normalize `www.github.com` → `github.com` in both `nvim-current/init.lua` and `nvim-current/nvim-pack-lock.json` (and consider updating `echasnovski/mini.nvim` → `nvim-mini/mini.nvim`, though GitHub redirects automatically).
   - Optionally drop redundant `vim.opt.termguicolors = true` (auto-detected by core TUI in 0.12/0.13).
   - Optionally set `vim.g.loaded_nvim_dir_plugin = true` if you want `nvim-tree.lua` to take over `nvim .` on Neovim 0.13 (note: harmless no-op on v0.12.2).
2. **After upgrading to Neovim 0.13:**
   - Run `:packupdate` (or `vim.pack.update()`) to pull latest plugin fixes (e.g., `nvim-tree.lua` / `blink.cmp` / `nvim-lspconfig` URI deprecations), watching out for `blink.cmp` `2.0.0-*` prereleases matching `vim.version.range("1.*")`.
   - Run `:TSUpdate` to rebuild parsers if needed.
   - Review `Q` (now native multi-cursor) and check if you want the macro-replay mapping from `:help news-0.13`.
