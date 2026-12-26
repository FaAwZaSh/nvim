vim.opt.termguicolors = true
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local is_win = vim.fn.has("win32") == 1
local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })
local map = vim.keymap.set

local function autocmd(event, opts)
	opts.group = augroup
	vim.api.nvim_create_autocmd(event, opts)
end

-- ============================================================================
-- PLUGINS (vim.pack)
-- ============================================================================
autocmd("PackChanged", { -- must be defined before vim.pack.add
	callback = function(ev)
		if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	"https://github.com/tanvirtin/monokai.nvim",
	-- "https://github.com/folke/tokyonight.nvim",
	"https://www.github.com/echasnovski/mini.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/nvim-tree/nvim-tree.lua",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/JoosepAlviste/nvim-ts-context-commentstring",
	"https://www.github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/creativenull/efmls-configs-nvim",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	-- Jupyter notebooks; pinned because the project is very new
	{ src = "https://github.com/nolanmccleary/pyo.nvim", version = "1b8f27633c136e64374f1c8db3ceb94db9d93571" },
})

-- ============================================================================
-- APPEARANCE
-- ============================================================================
local function set_transparent()
	-- stylua: ignore
	local groups = {
		"Normal", "NormalNC", "EndOfBuffer", "NormalFloat", "FloatBorder", "SignColumn",
		"StatusLine", "StatusLineNC", "TabLine", "TabLineSel", "ColorColumn",
		"NvimTreeNormal", "NvimTreeNormalNC", "NvimTreeSignColumn", "NvimTreeEndOfBuffer",
	}
	for _, group in ipairs(groups) do
		vim.api.nvim_set_hl(0, group, { bg = "none" })
	end
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "none", fg = "#767676" })
	vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { fg = "#2a2a2a", bg = "none" })
end

vim.opt.background = "dark"
-- vim.cmd.colorscheme("tokyonight-night")
require("monokai").setup({ palette = require("monokai").classic })
set_transparent()
autocmd("ColorScheme", { callback = set_transparent })

-- ============================================================================
-- OPTIONS
-- ============================================================================
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 10

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.signcolumn = "yes"
vim.opt.colorcolumn = "100"
vim.opt.showmatch = true
vim.opt.completeopt = "menuone,noinsert,noselect"
vim.opt.showmode = false -- shown in the statusline
vim.opt.pumheight = 10
vim.opt.pumblend = 10
vim.opt.conceallevel = 2
vim.opt.synmaxcol = 300
vim.opt.fillchars = { eob = " " } -- hide "~" on empty lines
vim.opt.list = true
vim.opt.listchars = { tab = "│ ", leadmultispace = "│ ", trail = " " }
local function set_listchars(width)
	if width >= 2 then
		vim.opt_local.listchars = { tab = "│ ", leadmultispace = "│" .. (" "):rep(width - 1), trail = " " }
	end
end
local function detect_indent_width(buf)
	local counts, prev = {}, 0
	for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 500, false)) do
		local spaces = line:match("^( +)[^ ]")
		if spaces then
			local n = #spaces
			local d = math.abs(n - prev)
			if d >= 2 and d <= 8 then
				counts[d] = (counts[d] or 0) + 1
			end
			prev = n
		elseif line:match("^[^%s]") then
			prev = 0
		end
	end
	local best, best_n = nil, 0
	for width, n in pairs(counts) do
		if n > best_n or (n == best_n and width < best) then
			best, best_n = width, n
		end
	end
	return best or vim.fn.shiftwidth()
end
autocmd({ "BufReadPost", "BufWinEnter", "FileType" }, {
	callback = function(ev)
		if ev.buf == vim.api.nvim_get_current_buf() then
			set_listchars(detect_indent_width(ev.buf))
		end
	end,
})
autocmd("OptionSet", {
	pattern = { "shiftwidth", "tabstop" },
	callback = function()
		set_listchars(vim.fn.shiftwidth())
	end,
})
vim.o.winborder = "rounded"

vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false
vim.opt.undofile = true
vim.opt.updatetime = 300
vim.opt.timeoutlen = 500

vim.opt.path:append("**")
vim.opt.mouse = "a"
vim.opt.clipboard:append("unnamedplus")

vim.opt.guicursor =
	"n-v-c:block,i-ci-ve:block,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.wildmode = "longest:full,full"
vim.opt.diffopt:append("linematch:60")
vim.opt.redrawtime = 10000
vim.opt.maxmempattern = 20000

-- ============================================================================
-- KEYMAPS
-- ============================================================================
-- Inverted vertical movement (k = down, j = up, wrap-aware)
for key, dir in pairs({ k = { "j", "Down" }, j = { "k", "Up" } }) do
	map({ "n", "x", "o" }, key, function()
		return vim.v.count == 0 and "g" .. dir[1] or dir[1]
	end, { expr = true, silent = true, desc = dir[2] .. " (wrap-aware)" })
end

map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlights" })
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "J", "mzJ`z", { desc = "Join lines and keep cursor position" })
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

map("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })
map({ "n", "v" }, "<leader>x", '"_d', { desc = "Delete without yanking" })

map("n", "<leader>bn", ":bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", ":bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bd", function()
	require("mini.bufremove").delete(0, false)
end, { desc = "Delete buffer (keep window layout)" })

map("n", "<leader>wc", "<cmd>close<CR>", { desc = "Close current window" })
map("n", "<leader>wo", "<cmd>only<CR>", { desc = "Close other windows" })
map("n", "<leader>sv", ":vsplit<CR>", { desc = "Split window vertically" })
map("n", "<leader>sh", ":split<CR>", { desc = "Split window horizontally" })
map("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
map("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
map("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })
map({ "n", "x" }, "<leader>fm", function()
	vim.lsp.buf.format({ name = "efm", timeout_ms = 2000 })
end, { desc = "Format buffer or selection (efm)" })
-- Move between Neovim windows, continuing into tmux panes at the edge
local last_was_tmux = false
autocmd("WinEnter", {
	callback = function()
		last_was_tmux = false
	end,
})

local function navigate(dir)
	local to_tmux = dir == "p" and last_was_tmux
	local win = vim.api.nvim_get_current_win()
	if not to_tmux then
		if not pcall(vim.cmd.wincmd, dir) then
			return -- not allowed in the command-line window
		end
		to_tmux = win == vim.api.nvim_get_current_win()
	end
	if vim.env.TMUX and to_tmux then
		local flag = ({ h = "-L", j = "-D", k = "-U", l = "-R", p = "-l" })[dir]
		local socket = vim.split(vim.env.TMUX, ",")[1]
		local exe = vim.env.TMUX:find("tmate") and "tmate" or "tmux"
		vim.fn.system({ exe, "-S", socket, "select-pane", "-t", vim.env.TMUX_PANE, flag })
		last_was_tmux = true
	else
		last_was_tmux = false
	end
end

for key, dir in pairs({ ["<C-h>"] = "h", ["<C-j>"] = "j", ["<C-k>"] = "k", ["<C-l>"] = "l", ["<C-\\>"] = "p" }) do
	map("n", key, function()
		navigate(dir)
	end, { silent = true, desc = "Move to window/pane (" .. dir .. ")" })
end

map("n", "<leader>pa", function()
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	print("file:", path)
end, { desc = "Copy full file path" })

map("n", "<leader>ud", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })

-- ============================================================================
-- AUTOCMDS
-- ============================================================================
-- Open PDFs in the default system viewer
autocmd("BufReadCmd", {
	pattern = "*.pdf",
	callback = function(args)
		vim.ui.open(vim.api.nvim_buf_get_name(args.buf))
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(args.buf) then
				vim.api.nvim_buf_delete(args.buf, { force = true })
			end
		end)
	end,
})

-- Format on save, only when efm is attached
autocmd("BufWritePre", {
	callback = function(args)
		local bo = vim.bo[args.buf]
		if bo.buftype ~= "" or not bo.modifiable or vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		if #vim.lsp.get_clients({ bufnr = args.buf, name = "efm" }) > 0 then
			pcall(vim.lsp.buf.format, { bufnr = args.buf, timeout_ms = 2000, name = "efm" })
		end
	end,
})

autocmd("TextYankPost", {
	callback = function()
		-- hl_op is new in 0.13; on_yank covers 0.12
		(vim.hl.hl_op or vim.hl.on_yank)()
	end,
})

autocmd("BufReadPost", {
	desc = "Restore last cursor position",
	callback = function()
		local pos = vim.api.nvim_buf_get_mark(0, '"')
		if not vim.o.diff and pos[1] >= 1 and pos[1] <= vim.api.nvim_buf_line_count(0) then
			pcall(vim.api.nvim_win_set_cursor, 0, pos)
		end
	end,
})

autocmd("FileType", {
	pattern = { "markdown", "text", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})

-- ============================================================================
-- TREESITTER
-- ============================================================================
local ts_config = require("nvim-treesitter.config")

-- skips parsers that are already installed
-- stylua: ignore
require("nvim-treesitter").install({
	"vim", "vimdoc", "c", "cpp", "c_sharp", "html", "css", "javascript", "json", "lua", "markdown",
	"markdown_inline", "python", "typescript", "vue", "svelte", "bash", "tsx", "yaml", "dockerfile",
	"java", "latex",
})

autocmd("FileType", {
	callback = function(args)
		if vim.list_contains(ts_config.get_installed(), vim.treesitter.language.get_lang(args.match)) then
			vim.treesitter.start(args.buf)
		end
	end,
})

-- ============================================================================
-- JUPYTER NOTEBOOKS
-- ============================================================================
require("pyo").setup()

map("n", "<leader>mi", "<cmd>Jstart<CR>", { desc = "Start Jupyter server" })
map("n", "<leader>mc", ":Jr ", { desc = "Run cell by number" })
map("n", "<leader>ma", "<cmd>Ja<CR>", { desc = "Run all cells" })
map("n", "<leader>mv", "<cmd>Jview<CR>", { desc = "Toggle notebook preview" })
map("n", "<leader>mx", "<cmd>Jinterrupt<CR>", { desc = "Interrupt kernel" })
map("n", "<leader>mq", "<cmd>Jstop<CR>", { desc = "Stop Jupyter server" })

-- ============================================================================
-- FILE EXPLORER, FUZZY FINDER & MINI SUITE
-- ============================================================================
require("nvim-tree").setup({
	on_attach = function(bufnr)
		local api = require("nvim-tree.api")
		api.config.mappings.default_on_attach(bufnr)

		local function open_or_external()
			local node = api.tree.get_node_under_cursor()
			if node and node.type == "file" and node.absolute_path:lower():match("%.pdf$") then
				vim.ui.open(node.absolute_path)
			else
				api.node.open.edit()
			end
		end

		for _, key in ipairs({ "<CR>", "o", "<2-LeftMouse>" }) do
			map("n", key, open_or_external, {
				desc = "nvim-tree: Open (external viewer for PDF)",
				buffer = bufnr,
				silent = true,
				nowait = true,
			})
		end
	end,
	view = { width = 35 },
	filters = { dotfiles = false },
	renderer = { group_empty = true },
})
map("n", "<leader>e", function()
	require("nvim-tree.api").tree.toggle()
end, { desc = "Toggle NvimTree" })

local function fzf(picker)
	return function()
		require("fzf-lua")[picker]()
	end
end
map("n", "<leader>ff", fzf("files"), { desc = "FZF Files" })
map("n", "<leader>fg", fzf("live_grep"), { desc = "FZF Live Grep" })
map("n", "<leader>fb", fzf("buffers"), { desc = "FZF Buffers" })
map("n", "<leader>fh", fzf("help_tags"), { desc = "FZF Help Tags" })
map("n", "<leader>fx", fzf("diagnostics_document"), { desc = "FZF Diagnostics Document" })
map("n", "<leader>fX", fzf("diagnostics_workspace"), { desc = "FZF Diagnostics Workspace" })

require("ts_context_commentstring").setup({ enable_autocmd = false })
require("mini.comment").setup({
	options = {
		custom_commentstring = function()
			return require("ts_context_commentstring.internal").calculate_commentstring() or vim.bo.commentstring
		end,
	},
})

-- stylua: ignore
for _, module in ipairs({
	"ai", "move", "surround", "cursorword", "pairs",
	"trailspace", "bufremove", "notify", "icons", "git",
}) do
	require("mini." .. module).setup()
end

local indentscope = require("mini.indentscope")
indentscope.setup({
	symbol = "│",
	draw = {
		delay = 0,
		animation = indentscope.gen_animation.none(),
	},
})

require("lualine").setup({
	options = {
		--	theme = "tokyonight-night",
		theme = "auto",
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { { "branch", icon = "\u{e725}" } },
		lualine_c = { "filename" },
		lualine_x = {
			function()
				local size = vim.fn.getfsize(vim.fn.expand("%"))
				if size < 0 then
					return ""
				elseif size < 1024 then
					return size .. "B"
				elseif size < 1024 * 1024 then
					return string.format("%.1fK", size / 1024)
				end
				return string.format("%.1fM", size / 1024 / 1024)
			end,
			"filetype",
		},
		lualine_y = { "location" },
		lualine_z = { "progress" },
	},
	inactive_sections = {
		lualine_c = { "filename" },
		lualine_x = { "filetype" },
	},
})

local miniclue = require("mini.clue")
miniclue.setup({
	triggers = {
		{ mode = "n", keys = "<Leader>" },
		{ mode = "x", keys = "<Leader>" },
		{ mode = "n", keys = "g" },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
	},
	clues = { miniclue.gen_clues.builtin_completion() },
})

-- Per-directory sessions when started without arguments
local sessions = require("mini.sessions")
sessions.setup({ autowrite = false })
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize" }

local function session_name() -- valid filename on Windows and Linux
	return (vim.fn.getcwd():gsub("[\\/:]", "%%"))
end

autocmd("VimEnter", {
	nested = true,
	callback = function()
		if vim.fn.argc() == 0 and sessions.detected[session_name()] then
			sessions.read(session_name(), { verbose = false })
		end
	end,
})

autocmd("VimLeavePre", {
	callback = function()
		if vim.fn.argc() ~= 0 then
			return
		end
		for _, b in ipairs(vim.api.nvim_list_bufs()) do
			if vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= "" then
				pcall(function()
					require("nvim-tree.api").tree.close()
				end)
				sessions.write(session_name(), { verbose = false })
				return
			end
		end
	end,
})

local diff = require("mini.diff")
diff.setup({ view = { style = "sign", signs = { add = "▎", change = "▎", delete = "▎" } } })
map("n", "]h", function()
	diff.goto_hunk("next")
end, { desc = "Next git hunk" })
map("n", "[h", function()
	diff.goto_hunk("prev")
end, { desc = "Prev git hunk" })
map("n", "<leader>hs", "ghgh", { remap = true, desc = "Stage hunk under cursor" })
map("n", "<leader>hp", diff.toggle_overlay, { desc = "Preview diff overlay" })
map("n", "<leader>hb", function()
	require("mini.git").show_at_cursor()
end, { desc = "Git blame/show" })

-- ============================================================================
-- LSP, LINTING, FORMATTING & COMPLETION
-- ============================================================================
require("mason").setup()

local severity = vim.diagnostic.severity
vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 4 },
	signs = {
		text = {
			[severity.ERROR] = "\u{f057} ",
			[severity.WARN] = "\u{f071} ",
			[severity.INFO] = "\u{f05a}",
			[severity.HINT] = "\u{ea61}",
		},
	},
	severity_sort = true,
	float = { border = "rounded", source = true, header = "", prefix = "", focusable = false, style = "minimal" },
})

autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client then
			return
		end
		local bufnr = ev.buf
		local function lmap(lhs, rhs)
			map("n", lhs, rhs, { silent = true, buffer = bufnr })
		end

		lmap("<leader>gd", fzf("lsp_definitions"))
		lmap("<leader>gD", vim.lsp.buf.definition)
		lmap("<leader>gS", function()
			vim.cmd("vsplit")
			vim.lsp.buf.definition()
		end)
		lmap("<leader>ca", vim.lsp.buf.code_action)
		lmap("<leader>rn", vim.lsp.buf.rename)
		lmap("K", vim.lsp.buf.hover)
		lmap("<leader>D", function()
			vim.diagnostic.open_float({ scope = "line" })
		end)
		lmap("<leader>d", function()
			vim.diagnostic.open_float({ scope = "cursor" })
		end)
		lmap("<leader>nd", function()
			vim.diagnostic.jump({ count = 1 })
		end)
		lmap("<leader>pd", function()
			vim.diagnostic.jump({ count = -1 })
		end)
		lmap("<leader>fr", fzf("lsp_references"))
		lmap("<leader>ft", fzf("lsp_typedefs"))
		lmap("<leader>fs", fzf("lsp_document_symbols"))
		lmap("<leader>fw", fzf("lsp_workspace_symbols"))
		lmap("<leader>fi", fzf("lsp_implementations"))

		if client:supports_method("textDocument/codeAction", bufnr) then
			lmap("<leader>oi", function()
				vim.lsp.buf.code_action({
					context = { only = { "source.organizeImports" }, diagnostics = {} },
					apply = true,
				})
				vim.defer_fn(function()
					vim.lsp.buf.format({ bufnr = bufnr })
				end, 50)
			end)
		end
	end,
})

map("n", "<leader>q", function()
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Open diagnostic list" })

local select_keys = {
	["<CR>"] = { "accept", "fallback" },
	["<Down>"] = { "select_next", "fallback" },
	["<Up>"] = { "select_prev", "fallback" },
	["<C-k>"] = { "select_next", "fallback" },
	["<C-j>"] = { "select_prev", "fallback" },
	["<C-Space>"] = { "show", "hide" },
}
local function keymap(tab, s_tab)
	return vim.tbl_extend("force", { preset = "none", ["<Tab>"] = tab, ["<S-Tab>"] = s_tab }, select_keys)
end
local list = { selection = { preselect = false, auto_insert = false } }

local blink = require("blink.cmp")
blink.setup({
	keymap = keymap(
		{ "select_next", "snippet_forward", "fallback" },
		{ "select_prev", "snippet_backward", "fallback" }
	),
	cmdline = {
		keymap = keymap({ "select_next", "fallback" }, { "select_prev", "fallback" }),
		completion = { menu = { auto_show = true }, list = list },
	},
	completion = {
		menu = {
			auto_show = function()
				return vim.bo.filetype ~= "markdown"
			end,
		},
		list = list,
	},
	signature = { enabled = true },
	sources = { default = { "lsp", "path", "buffer", "snippets" } },
	fuzzy = { implementation = "prefer_rust", prebuilt_binaries = { download = true } },
})

vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })

vim.lsp.config("lua_ls", {
	settings = { Lua = { diagnostics = { globals = { "vim" } }, telemetry = { enable = false } } },
})

vim.lsp.config("tailwindcss", {
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local markers = require("lspconfig.util").insert_package_json(
			{ "tailwind.config.js", "tailwind.config.cjs", "tailwind.config.mjs", "tailwind.config.ts" },
			"tailwindcss",
			fname
		)
		local found = vim.fs.find(markers, { path = fname, upward = true })[1]
		if found then
			on_dir(vim.fs.dirname(found))
		end
	end,
})

local function formatter(name)
	return require("efmls-configs.formatters." .. name)
end
local function linter(name)
	return require("efmls-configs.linters." .. name)
end

local prettier = formatter("prettier_d")
local c_tools = { formatter("clang_format"), linter("cpplint") }
local js_tools = { linter("eslint_d"), prettier }
local languages = {
	c = c_tools,
	cpp = c_tools,
	css = { prettier },
	dockerfile = { linter("hadolint") },
	html = { prettier },
	javascript = js_tools,
	javascriptreact = js_tools,
	json = { formatter("fixjson") },
	jsonc = { prettier },
	lua = { formatter("stylua") },
	python = { linter("ruff"), formatter("ruff") },
	sh = { linter("shellcheck"), formatter("shfmt") },
	typescript = js_tools,
	typescriptreact = js_tools,
	vue = js_tools,
	svelte = js_tools,
}
vim.lsp.config("efm", {
	filetypes = vim.tbl_keys(languages),
	init_options = {
		documentFormatting = true,
		documentRangeFormatting = true,
	},
	settings = { languages = languages },
	root_dir = function(bufnr, on_dir)
		local name = vim.api.nvim_buf_get_name(bufnr)
		if not name:match("%.ipynb$") then
			on_dir(vim.fs.root(bufnr, ".git") or vim.fs.dirname(name))
		end
	end,
})

-- stylua: ignore
vim.lsp.enable({
	"lua_ls", "pyright", "bashls", "ts_ls", "clangd", "jsonls", "yamlls", "docker_language_server",
	"emmet_language_server", "tailwindcss", "efm", "jdtls", "texlab",
})

-- ============================================================================
-- FLOATING TERMINAL & FILE RUNNER
-- ============================================================================
autocmd("TermClose", {
	callback = function(args)
		if vim.v.event.status == 0 and vim.api.nvim_buf_is_valid(args.buf) then
			vim.api.nvim_buf_delete(args.buf, { force = true })
		end
	end,
})

autocmd("TermOpen", {
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.opt_local.signcolumn = "no"
	end,
})

local term = { buf = nil, win = nil }

local function close_terminal()
	if term.win and vim.api.nvim_win_is_valid(term.win) then
		vim.api.nvim_win_close(term.win, false)
		term.win = nil
		return true
	end
end

local function toggle_terminal()
	if close_terminal() then
		return
	end
	if not term.buf or not vim.api.nvim_buf_is_valid(term.buf) then
		term.buf = vim.api.nvim_create_buf(false, true)
		vim.bo[term.buf].bufhidden = "hide"
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	term.win = vim.api.nvim_open_win(term.buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
	})
	vim.wo[term.win].winblend = 0
	vim.wo[term.win].winhighlight = "Normal:FloatingTermNormal,FloatBorder:FloatingTermBorder"
	vim.api.nvim_set_hl(0, "FloatingTermNormal", { bg = "none" })
	vim.api.nvim_set_hl(0, "FloatingTermBorder", { bg = "none" })

	if vim.bo[term.buf].buftype ~= "terminal" then
		vim.fn.jobstart(vim.o.shell, { term = true })
	end
	vim.cmd("startinsert")

	autocmd("BufLeave", {
		buffer = term.buf,
		once = true,
		callback = function()
			close_terminal()
		end,
	})
end

map("n", "<leader>t", toggle_terminal, { silent = true, desc = "Toggle floating terminal" })
-- double <Esc> so a single <Esc> still reaches the shell
map("t", "<Esc><Esc>", "<C-\\><C-n>", { silent = true, desc = "Terminal normal mode" })
map("t", "<C-q>", close_terminal, { silent = true, desc = "Close floating terminal" })

map("n", "<leader>R", function()
	vim.cmd("write")
	-- a notebook has filetype "python" but can't be run as a script
	local ft = vim.fn.expand("%:e") == "ipynb" and "ipynb" or vim.bo.filetype
	local sep = is_win and "\\" or "/"
	local raw_dir = vim.fn.expand("%:h")
	local stem = vim.fn.expand("%:t:r")
	local file = vim.fn.shellescape(vim.fn.expand("%"))
	local out = vim.fn.shellescape((is_win and "" or "./") .. vim.fn.expand("%:r") .. (is_win and ".exe" or ""))

	-- LaTeX: keep .aux/.log etc. in build/, move the PDF next to the source and open it
	local tex_cmd
	if ft == "tex" or ft == "plaintex" then
		local build = raw_dir .. sep .. "build"
		vim.fn.mkdir(build, "p")
		local built_pdf = vim.fn.shellescape(build .. sep .. stem .. ".pdf")
		local final_pdf = vim.fn.shellescape(raw_dir .. sep .. stem .. ".pdf")
		local move = (is_win and "move /Y " or "mv -f ") .. built_pdf .. " " .. final_pdf
		local open = is_win and ('start "" ' .. final_pdf) or ("xdg-open " .. final_pdf .. " >/dev/null 2>&1 &")
		tex_cmd = "pdflatex -interaction=nonstopmode -halt-on-error -output-directory="
			.. vim.fn.shellescape(build)
			.. " "
			.. file
			.. " && "
			.. move
			.. " && "
			.. open
	end

	local cmd = ({
		python = (is_win and "python " or "python3 ") .. file,
		c = "gcc " .. file .. " -o " .. out .. " && " .. out,
		cpp = "g++ " .. file .. " -o " .. out .. " && " .. out,
		javascript = "node " .. file,
		lua = "lua " .. file,
		java = "javac " .. file .. " && java -cp " .. vim.fn.shellescape(raw_dir) .. " " .. vim.fn.shellescape(stem),
		tex = tex_cmd,
		plaintex = tex_cmd,
	})[ft]

	if cmd then
		local pause = is_win and " & pause" or [[ ; printf "\nPress Enter to close..."; read _]]
		vim.cmd("split | terminal " .. cmd .. pause)
		vim.cmd("startinsert")
	else
		print("No run command configured for filetype: " .. ft)
	end
end, { desc = "Save and run current file" })
