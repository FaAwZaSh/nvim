-- ~/.config/nvim/init.lua
-- Plugin-free Neovim config: C/C++, Python, Java, LaTeX (needs Neovim >= 0.11).
-- Read it top to bottom: each section is independent.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

--------------------------------------------------------------------------
-- 1. OPTIONS
--------------------------------------------------------------------------
local o = vim.opt

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.termguicolors = true
o.scrolloff = 8
o.wrap = false
o.showmode = false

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

o.completeopt = { "menu", "menuone", "noselect", "popup" }

vim.g.tex_flavor = "latex"     -- treat every .tex file as LaTeX (not plain TeX)

--------------------------------------------------------------------------
-- 2. COLOURS (built-in; alternatives: "retrobox", "sorbet", "lunaperche")
--------------------------------------------------------------------------
vim.cmd.colorscheme("habamax")

--------------------------------------------------------------------------
-- 3. STATUSLINE (mode block colours are borrowed from the active theme)
--------------------------------------------------------------------------
local mode_names = {
  n = { "NORMAL", "StlNormal" },   i = { "INSERT", "StlInsert" },
  v = { "VISUAL", "StlVisual" },   V = { "V-LINE", "StlVisual" },
  ["\22"] = { "V-BLOCK", "StlVisual" },
  c = { "COMMAND", "StlCommand" }, R = { "REPLACE", "StlReplace" },
  t = { "TERMINAL", "StlInsert" },
}

-- Read the foreground colour of an existing highlight group.
local function hl_fg(name, fallback)
  local ok, h = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return (ok and h.fg) or fallback
end

local function define_statusline_colors()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local fg = normal.bg or 0x000000   -- text colour = the theme's background
  local blocks = {
    StlNormal  = hl_fg("DiagnosticInfo", 0x5f87ff),
    StlInsert  = hl_fg("DiagnosticOk",   0x5faf5f),
    StlVisual  = hl_fg("DiagnosticHint", 0xaf87ff),
    StlCommand = hl_fg("DiagnosticWarn", 0xffaf5f),
    StlReplace = hl_fg("DiagnosticError", 0xff5f5f),
  }
  for name, bg in pairs(blocks) do
    vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = true })
  end
end
define_statusline_colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = define_statusline_colors })

function _G.Statusline()
  local mode = vim.api.nvim_get_mode().mode
  local info = mode_names[mode] or { mode, "StlNormal" }

  local diag = ""
  local counts = vim.diagnostic.count(0)
  local sev = vim.diagnostic.severity
  if (counts[sev.ERROR] or 0) > 0 then
    diag = diag .. "%#DiagnosticError# E" .. counts[sev.ERROR] .. " "
  end
  if (counts[sev.WARN] or 0) > 0 then
    diag = diag .. "%#DiagnosticWarn# W" .. counts[sev.WARN] .. " "
  end

  return table.concat({
    "%#" .. info[2] .. "# " .. info[1] .. " %*",
    " %f %m%r",
    "%=",
    diag, "%* %y  %l:%c  %p%% ",
  })
end
o.statusline = "%!v:lua.Statusline()"

--------------------------------------------------------------------------
-- 4. LSP SERVERS
--    Each server is only enabled if its program is installed, so a missing
--    tool never throws errors. See the install notes at the bottom.
--------------------------------------------------------------------------
local function enable_if_installed(name, exe)
  if vim.fn.executable(exe) == 1 then vim.lsp.enable(name) end
end

-- C / C++ -----------------------------------------------------------------
vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--header-insertion=never" },
  filetypes = { "c", "cpp" },
  root_markers = { "compile_commands.json", ".clangd", ".clang-format", ".git" },
})
enable_if_installed("clangd", "clangd")

-- Python: pyright = completion + type errors, ruff = fast lint + formatting
vim.lsp.config("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt",
                   "pyrightconfig.json", ".git" },
  settings = {
    python = { analysis = {
      typeCheckingMode = "basic",       -- "off" | "basic" | "standard" | "strict"
      autoSearchPaths = true,
      useLibraryCodeForTypes = true,
    } },
  },
})
enable_if_installed("pyright", "pyright-langserver")

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
})
enable_if_installed("ruff", "ruff")

-- Java: jdtls needs a per-project data folder, so `cmd` is a function.
vim.lsp.config("jdtls", {
  cmd = function(dispatchers, config)
    local project = vim.fs.basename(config.root_dir or vim.fn.getcwd())
    local data = vim.fn.stdpath("cache") .. "/jdtls/" .. project
    return vim.lsp.rpc.start({ "jdtls", "-data", data }, dispatchers)
  end,
  filetypes = { "java" },
  root_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle",
                   "mvnw", "gradlew", ".git" },
})
enable_if_installed("jdtls", "jdtls")

-- LaTeX: texlab = completion, citations, labels, chktex lint, building
vim.lsp.config("texlab", {
  cmd = { "texlab" },
  filetypes = { "tex", "plaintex", "bib" },
  root_markers = { ".latexmkrc", "latexmkrc", ".texlabroot", "texlabroot", "Tectonic.toml", ".git" },
  settings = {
    texlab = {
      build = {
        executable = "latexmk",
        args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
        onSave = false,                  -- set true to rebuild on every save
        forwardSearchAfter = true,
      },
      chktex = { onOpenAndSave = true, onEdit = false },   -- lint warnings
      -- PDF viewer for jump-to-PDF (<leader>lv). Change to your viewer:
      --   okular: "--unique", "file:%p#src:%l%f"  |  evince/sioyek: see texlab docs
      forwardSearch = {
        executable = "zathura",
        args = { "--synctex-forward", "%l:1:%f", "%p" },
      },
    },
  },
})
enable_if_installed("texlab", "texlab")

--------------------------------------------------------------------------
-- 4b. LSP ATTACH: completion popup + keymaps
--------------------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then return end

    -- Let pyright own hover docs; ruff only lints/formats.
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    if client:supports_method("textDocument/completion") then
      -- Trigger the popup while typing letters, like an IDE.
      local chars = {}
      for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_.:>"):gmatch(".") do
        chars[#chars + 1] = c
      end
      if client.name == "texlab" then            -- LaTeX commands / args
        vim.list_extend(chars, { "\\", "{", ",", "/" })
      end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = ev.buf }) end
    map("gd", vim.lsp.buf.definition)
    map("<leader>f", vim.lsp.buf.format)
    -- built in: K (hover), grn (rename), gra (code action),
    --           grr (references), <C-w>d (error under cursor)
  end,
})

-- Tab / Shift-Tab: walk the completion popup or snippet placeholders.
vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-n>" end
  if vim.snippet.active({ direction = 1 }) then
    vim.schedule(function() vim.snippet.jump(1) end)
    return ""
  end
  return "<Tab>"
end, { expr = true })

vim.keymap.set("i", "<S-Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-p>" end
  if vim.snippet.active({ direction = -1 }) then
    vim.schedule(function() vim.snippet.jump(-1) end)
    return ""
  end
  return "<S-Tab>"
end, { expr = true })

-- Enter: accept the highlighted completion item, otherwise newline.
vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true })

--------------------------------------------------------------------------
-- 5. DIAGNOSTICS (syntax / type errors display)
--------------------------------------------------------------------------
vim.diagnostic.config({
  virtual_text = { prefix = "●", spacing = 2 },
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = "E", [vim.diagnostic.severity.WARN] = "W",
    [vim.diagnostic.severity.INFO] = "I",  [vim.diagnostic.severity.HINT] = "H",
  } },
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

local full_lines = false
vim.keymap.set("n", "<leader>dl", function()
  full_lines = not full_lines
  vim.diagnostic.config({ virtual_lines = full_lines, virtual_text = not full_lines })
end, { desc = "Toggle full diagnostic lines" })
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>dq", vim.diagnostic.setqflist)   -- all errors -> quickfix
-- built in: ]d and [d jump to next/previous error.

--------------------------------------------------------------------------
-- 6. FILE EXPLORER + FIND + GREP
--------------------------------------------------------------------------
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 25
vim.keymap.set("n", "<leader>e", "<cmd>Lexplore<CR>")

o.path:append("**")
o.wildignore:append({ "*.o", "*.out", "*.class", "*.pyc", "*/__pycache__/*",
                      "*.aux", "*.log", "*.toc", "*.synctex.gz", "*.fls",
                      "*.fdb_latexmk", "*/.git/*", "*/build/*" })
vim.keymap.set("n", "<leader>ff", ":find ")
vim.keymap.set("n", "<leader>fb", ":ls<CR>:b<Space>")

if vim.fn.executable("rg") == 1 then
  o.grepprg = "rg --vimgrep --smart-case"
  o.grepformat = "%f:%l:%c:%m"
end
vim.keymap.set("n", "<leader>fg", ":silent grep ")
vim.api.nvim_create_autocmd("QuickFixCmdPost", { pattern = "grep", command = "copen" })

--------------------------------------------------------------------------
-- 7. AUTOCOMMANDS
--------------------------------------------------------------------------
-- Format on save, only for these languages (LaTeX is left alone on purpose).
local format_on_save = { c = true, cpp = true, python = true, java = true }
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(ev)
    if not format_on_save[vim.bo[ev.buf].filetype] then return end
    local clients = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" })
    if #clients > 0 then vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 2000 }) end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() (vim.hl or vim.highlight).on_yank({ timeout = 150 }) end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

--------------------------------------------------------------------------
-- 8. KEYMAPS
--------------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>")
map("n", "<C-h>", "<C-w>h"); map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k"); map("n", "<C-l>", "<C-w>l")
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- <leader>r = run the current file (default is C++, overridden per language).
map("n", "<leader>r", function()
  vim.cmd("write")
  vim.cmd("!g++ -std=c++17 -Wall -Wextra -g % -o %:r && ./%:r")
end)

--------------------------------------------------------------------------
-- 9. PER-LANGUAGE SETTINGS
--------------------------------------------------------------------------
local function ft(pattern, fn)
  vim.api.nvim_create_autocmd("FileType", { pattern = pattern, callback = fn })
end

ft("python", function(ev)
  vim.keymap.set("n", "<leader>r", function()
    vim.cmd("write"); vim.cmd("!python3 %")
  end, { buffer = ev.buf })
end)

ft("java", function(ev)
  -- `java File.java` runs a single-file program directly (JDK 11+).
  vim.keymap.set("n", "<leader>r", function()
    vim.cmd("write"); vim.cmd("!java %")
  end, { buffer = ev.buf })
end)

ft({ "tex", "plaintex", "bib" }, function(ev)
  vim.opt_local.wrap = true            -- prose: wrap long lines
  vim.opt_local.linebreak = true       -- ...at word boundaries
  vim.opt_local.breakindent = true
  vim.opt_local.spell = true           -- spell check (]s [s z= to navigate/fix)
  vim.opt_local.spelllang = "en"
  vim.opt_local.shiftwidth = 2
  vim.opt_local.tabstop = 2
  vim.opt_local.conceallevel = 0       -- set to 2 to render \alpha etc. as symbols
  -- Move by screen line, since lines are wrapped.
  vim.keymap.set("n", "j", "gj", { buffer = ev.buf })
  vim.keymap.set("n", "k", "gk", { buffer = ev.buf })

  local function texlab(method, with_position)
    local client = vim.lsp.get_clients({ bufnr = ev.buf, name = "texlab" })[1]
    if not client then return vim.notify("texlab is not running", vim.log.levels.WARN) end
    local params = with_position
      and vim.lsp.util.make_position_params(0, client.offset_encoding)
      or { textDocument = vim.lsp.util.make_text_document_params(ev.buf) }
    client:request(method, params, function(err, res)
      if err then vim.notify(err.message, vim.log.levels.ERROR) end
    end, ev.buf)
  end

  vim.keymap.set("n", "<leader>lb", function()          -- build PDF
    vim.cmd("write"); texlab("textDocument/build", false)
    vim.notify("Building…")
  end, { buffer = ev.buf, desc = "LaTeX build" })
  vim.keymap.set("n", "<leader>lv", function()          -- jump to PDF position
    texlab("textDocument/forwardSearch", true)
  end, { buffer = ev.buf, desc = "LaTeX view PDF" })
  vim.keymap.set("n", "<leader>lc", "<cmd>!latexmk -c %<CR>",   -- clean aux files
    { buffer = ev.buf, desc = "LaTeX clean" })
end)

--------------------------------------------------------------------------
-- INSTALL NOTES (one-time, outside Neovim)
--   Python : npm i -g pyright     and     pipx install ruff   (or pip install ruff)
--   Java   : install JDK 17+ and jdtls
--              macOS: brew install jdtls | Arch: pacman -S jdtls
--              other: download from https://download.eclipse.org/jdtls/snapshots/
--              and put its `jdtls` script on your PATH
--   LaTeX  : install TeX Live (includes latexmk + chktex), plus texlab
--              macOS: brew install texlab | Arch: pacman -S texlab
--              any:   cargo install --locked texlab
--            and a PDF viewer, e.g. zathura (Linux) / Skim or Okular
--   Check status inside nvim with :checkhealth vim.lsp   and   :lsp
--------------------------------------------------------------------------
