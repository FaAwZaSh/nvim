local is_win = vim.fn.has("win32") == 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "
-- Prevent Neovim 0.13's built-in dir.lua from shadowing nvim-tree.lua on `nvim .`
vim.g.loaded_nvim_dir_plugin = true

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- ============================================================================
-- PLUGINS (vim.pack)
-- ============================================================================
vim.api.nvim_create_autocmd("PackChanged", {
	group = augroup,
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	"https://github.com/folke/tokyonight.nvim",
	"https://github.com/nvim-mini/mini.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/nvim-tree/nvim-tree.lua",
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		version = "main",
	},
	"https://github.com/JoosepAlviste/nvim-ts-context-commentstring",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/creativenull/efmls-configs-nvim",
	{
		src = "https://github.com/saghen/blink.cmp",
		version = vim.version.range("1.*"),
	},
	"https://github.com/christoomey/vim-tmux-navigator",
})

vim.opt.background = "dark"
vim.cmd.colorscheme("tokyonight-night")

local function set_transparent()
	local groups = {
		"Normal",
		"NormalNC",
		"EndOfBuffer",
		"NormalFloat",
		"FloatBorder",
		"SignColumn",
		"StatusLine",
		"StatusLineNC",
		"TabLine",
		"TabLineFill",
		"TabLineSel",
		"ColorColumn",
		"NvimTreeNormal",
		"NvimTreeNormalNC",
		"NvimTreeSignColumn",
		"NvimTreeEndOfBuffer",
		"FloatingTermNormal",
		"FloatingTermBorder",
	}
	for _, g in ipairs(groups) do
		vim.api.nvim_set_hl(0, g, { bg = "none" })
	end
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "none", fg = "#767676" })
	vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { fg = "#2a2a2a", bg = "none" })
end

set_transparent()
-- Re-apply after any :colorscheme change (which resets highlight groups)
vim.api.nvim_create_autocmd("ColorScheme", { group = augroup, callback = set_transparent })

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
vim.opt.showmode = false
vim.opt.pumheight = 10
vim.opt.pumblend = 10
vim.opt.synmaxcol = 300
vim.opt.fillchars = { eob = " " }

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
vim.opt.diffopt:remove("linematch:40")
vim.opt.diffopt:append("linematch:60")
vim.opt.redrawtime = 10000
vim.opt.maxmempattern = 20000

-- ============================================================================
-- HELPERS
-- ============================================================================
local function fzf(fn, opts)
	return function()
		require("fzf-lua")[fn](opts)
	end
end

local function buf_delete_keep_layout(bufnr)
	if bufnr == nil or bufnr == 0 then
		bufnr = vim.api.nvim_get_current_buf()
	end
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	if vim.bo[bufnr].modified then
		vim.notify("Unsaved changes; write buffer first (:w) or delete with :bd!", vim.log.levels.WARN)
		return
	end

	local wins = vim.fn.win_findbuf(bufnr)
	if #wins > 0 then
		local alt = vim.fn.bufnr("#")
		if alt <= 0 or alt == bufnr or not vim.api.nvim_buf_is_valid(alt) or not vim.bo[alt].buflisted then
			alt = -1
			for _, b in ipairs(vim.api.nvim_list_bufs()) do
				if b ~= bufnr and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
					alt = b
					break
				end
			end
		end
		if alt <= 0 then
			alt = vim.api.nvim_create_buf(true, false)
		end
		for _, win in ipairs(wins) do
			vim.api.nvim_win_set_buf(win, alt)
		end
	end

	if vim.api.nvim_buf_is_valid(bufnr) then
		pcall(vim.api.nvim_buf_delete, bufnr, { force = false })
	end
end

local function format_with_efm(bufnr)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	local has_efm = false
	for _, c in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
		if c.name == "efm" then
			has_efm = true
			break
		end
	end
	if not has_efm then
		return
	end
	pcall(vim.lsp.buf.format, {
		bufnr = bufnr,
		timeout_ms = 2000,
		filter = function(c)
			return c.name == "efm"
		end,
	})
end

-- ============================================================================
-- KEYMAPS
-- ============================================================================
-- Inverted vertical movement (k = down, j = up, wrap-aware)
vim.keymap.set({ "n", "x", "o" }, "k", function()
	return vim.v.count == 0 and "gj" or "j"
end, { expr = true, silent = true, desc = "Down (wrap-aware)" })
vim.keymap.set({ "n", "x", "o" }, "j", function()
	return vim.v.count == 0 and "gk" or "k"
end, { expr = true, silent = true, desc = "Up (wrap-aware)" })

-- Mapped to <Esc> so <leader>ca (code action) does not wait for a second key
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlights" })

vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

vim.keymap.set("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })
vim.keymap.set({ "n", "v" }, "<leader>x", '"_d', { desc = "Delete without yanking" })

vim.keymap.set("n", "<leader>bn", ":bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", ":bprevious<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>bd", function()
	buf_delete_keep_layout(0)
end, { desc = "Delete buffer (keep window layout)" })

vim.keymap.set("n", "<leader>wc", "<cmd>close<CR>", { desc = "Close current window" })
vim.keymap.set("n", "<leader>wo", "<cmd>only<CR>", { desc = "Close other windows" })

vim.keymap.set("n", "<C-h>", "<cmd>TmuxNavigateLeft<CR>", { desc = "Move to left window/pane" })
vim.keymap.set("n", "<C-j>", "<cmd>TmuxNavigateDown<CR>", { desc = "Move to bottom window/pane" })
vim.keymap.set("n", "<C-k>", "<cmd>TmuxNavigateUp<CR>", { desc = "Move to top window/pane" })
vim.keymap.set("n", "<C-l>", "<cmd>TmuxNavigateRight<CR>", { desc = "Move to right window/pane" })

vim.keymap.set("n", "<leader>sv", ":vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>sh", ":split<CR>", { desc = "Split window horizontally" })
vim.keymap.set("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })

vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines and keep cursor position" })

vim.keymap.set("n", "<leader>pa", function()
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	print("file:", path)
end, { desc = "Copy full file path" })

vim.keymap.set("n", "<leader>ud", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })

vim.keymap.set("n", "<leader>ut", function()
	MiniTrailspace.trim()
end, { desc = "Trim trailing whitespace" })

-- ============================================================================
-- AUTOCMDS
-- ============================================================================
-- Open PDFs via fuzzy finder or :edit in the default system viewer
vim.api.nvim_create_autocmd("BufReadCmd", {
	group = augroup,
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

-- Format on save (only real modifiable file buffers with efm attached)
vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup,
	callback = function(args)
		if vim.bo[args.buf].buftype ~= "" or not vim.bo[args.buf].modifiable then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		format_with_efm(args.buf)
	end,
})

-- Highlight yanked text (uses hl_op on Neovim 0.13+ to avoid on_yank deprecation)
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		if vim.hl.hl_op then
			vim.hl.hl_op()
		else
			vim.hl.on_yank()
		end
	end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position",
	callback = function()
		if vim.o.diff then
			return
		end
		local last_pos = vim.api.nvim_buf_get_mark(0, '"')
		local row = last_pos[1]
		if row < 1 or row > vim.api.nvim_buf_line_count(0) then
			return
		end
		pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "text", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})

-- ============================================================================
-- TREESITTER & COMMENTSTRING
-- ============================================================================
do
	local treesitter = require("nvim-treesitter")
	treesitter.setup({})
	local ensure_installed = {
		"vim",
		"vimdoc",
		"rust",
		"c",
		"cpp",
		"go",
		"html",
		"css",
		"javascript",
		"json",
		"lua",
		"markdown", -- strictly for Neovim LSP hover (K) rendering
		"markdown_inline", -- strictly for Neovim LSP hover (K) rendering
		"python",
		"typescript",
		"bash",
		"tsx",
		"yaml",
		"dockerfile",
		"java",
		"latex",
	}

	local config = require("nvim-treesitter.config")
	local already_installed = config.get_installed()
	local parsers_to_install = {}
	for _, parser in ipairs(ensure_installed) do
		if not vim.tbl_contains(already_installed, parser) then
			table.insert(parsers_to_install, parser)
		end
	end
	if #parsers_to_install > 0 then
		treesitter.install(parsers_to_install)
	end

	local ts_group = vim.api.nvim_create_augroup("TreeSitterConfig", { clear = true })
	vim.api.nvim_create_autocmd("FileType", {
		group = ts_group,
		callback = function(args)
			local lang = vim.treesitter.language.get_lang(args.match)
			if lang and vim.list_contains(config.get_installed(), lang) then
				vim.treesitter.start(args.buf, lang)
			end
		end,
	})
end

require("ts_context_commentstring").setup({ enable_autocmd = false })
local get_option = vim.filetype.get_option
---@diagnostic disable-next-line: duplicate-set-field
vim.filetype.get_option = function(filetype, option)
	return option == "commentstring"
			and (require("ts_context_commentstring.internal").calculate_commentstring({ key = filetype }) or get_option(
				filetype,
				option
			))
		or get_option(filetype, option)
end

-- ============================================================================
-- FILE EXPLORER, FUZZY FINDER, MINI SUITE & LUALINE
-- ============================================================================
local function nvim_tree_on_attach(bufnr)
	local api = require("nvim-tree.api")
	api.config.mappings.default_on_attach(bufnr)

	local function open_or_external()
		local node = api.tree.get_node_under_cursor()
		if node and node.type == "file" and node.absolute_path:lower():match("%.pdf$") then
			vim.ui.open(node.absolute_path)
			return
		end
		api.node.open.edit()
	end

	for _, key in ipairs({ "<CR>", "o", "<2-LeftMouse>" }) do
		vim.keymap.set("n", key, open_or_external, {
			desc = "nvim-tree: Open (external viewer for PDF)",
			buf = bufnr,
			silent = true,
			nowait = true,
		})
	end
end

require("nvim-tree").setup({
	on_attach = nvim_tree_on_attach,
	view = { width = 35 },
	filters = { dotfiles = false },
	renderer = { group_empty = true },
})

vim.keymap.set("n", "<leader>e", function()
	require("nvim-tree.api").tree.toggle()
end, { desc = "Toggle NvimTree" })

vim.keymap.set("n", "<leader>ff", fzf("files"), { desc = "FZF Files" })
vim.keymap.set("n", "<leader>fg", fzf("live_grep"), { desc = "FZF Live Grep" })
vim.keymap.set("n", "<leader>fb", fzf("buffers"), { desc = "FZF Buffers" })
vim.keymap.set("n", "<leader>fh", fzf("help_tags"), { desc = "FZF Help Tags" })
vim.keymap.set("n", "<leader>fx", fzf("diagnostics_document"), { desc = "FZF Diagnostics Document" })
vim.keymap.set("n", "<leader>fX", fzf("diagnostics_workspace"), { desc = "FZF Diagnostics Workspace" })

for _, mod in ipairs({
	"ai",
	"move",
	"surround",
	"cursorword",
	"indentscope",
	"pairs",
	"trailspace",
	"notify",
	"icons",
}) do
	require("mini." .. mod).setup({})
end

require("lualine").setup({
	options = {
		theme = "tokyonight-night",
		icons_enabled = true,
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
		globalstatus = false,
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { { "branch", icon = "\u{e725}" } },
		lualine_c = { { "filename", path = 0 } },
		lualine_x = {
			function()
				local size = vim.fn.getfsize(vim.fn.expand("%"))
				if size < 0 then
					return ""
				elseif size < 1024 then
					return size .. "B"
				elseif size < 1024 * 1024 then
					return string.format("%.1fK", size / 1024)
				else
					return string.format("%.1fM", size / 1024 / 1024)
				end
			end,
			{ "filetype", icon_only = false },
		},
		lualine_y = { "location" },
		lualine_z = { "progress" },
	},
	inactive_sections = {
		lualine_c = { { "filename", path = 0 } },
		lualine_x = { "filetype" },
	},
})

require("mini.clue").setup({
	triggers = {
		{ mode = "n", keys = "<Leader>" },
		{ mode = "x", keys = "<Leader>" },
		{ mode = "n", keys = "g" },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
	},
	clues = {
		require("mini.clue").gen_clues.builtin_completion(),
	},
})

local MiniSessions = require("mini.sessions")
MiniSessions.setup({ autowrite = false })
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize" }

-- Sanitize /, \, and : so session filenames are valid on both Windows and Linux
local function project_session_name()
	return (vim.fn.getcwd():gsub("[\\/:]", "%%"))
end

vim.api.nvim_create_autocmd("VimEnter", {
	group = augroup,
	nested = true,
	callback = function()
		if vim.fn.argc() == 0 and MiniSessions.detected[project_session_name()] then
			MiniSessions.read(project_session_name(), { verbose = false })
		end
	end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = augroup,
	callback = function()
		if vim.fn.argc() ~= 0 then
			return
		end
		local has_file = false
		for _, b in ipairs(vim.api.nvim_list_bufs()) do
			if vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= "" then
				has_file = true
				break
			end
		end
		if not has_file then
			return
		end
		pcall(function()
			require("nvim-tree.api").tree.close()
		end)
		MiniSessions.write(project_session_name(), { verbose = false })
	end,
})

local MiniDiff = require("mini.diff")
MiniDiff.setup({
	view = {
		style = "sign",
		signs = { add = "▎", change = "▎", delete = "▎" },
	},
})

require("mini.git").setup({})

vim.keymap.set("n", "]h", function()
	MiniDiff.goto_hunk("next")
end, { desc = "Next git hunk" })
vim.keymap.set("n", "[h", function()
	MiniDiff.goto_hunk("prev")
end, { desc = "Prev git hunk" })
vim.keymap.set("n", "<leader>hs", "ghgh", { remap = true, desc = "Stage hunk under cursor" })
vim.keymap.set("n", "<leader>hp", function()
	MiniDiff.toggle_overlay()
end, { desc = "Preview diff overlay" })
vim.keymap.set("n", "<leader>hb", function()
	require("mini.git").show_at_cursor()
end, { desc = "Git blame/show" })

require("mason").setup({})

-- ============================================================================
-- LSP, LINTING, FORMATTING & COMPLETION
-- ============================================================================
vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 4 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "\u{f057} ",
			[vim.diagnostic.severity.WARN] = "\u{f071} ",
			[vim.diagnostic.severity.INFO] = "\u{f05a}",
			[vim.diagnostic.severity.HINT] = "\u{ea61}",
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
		focusable = false,
		style = "minimal",
	},
})

vim.o.winborder = "rounded"

local function lsp_on_attach(ev)
	local client = vim.lsp.get_client_by_id(ev.data.client_id)
	if not client then
		return
	end

	local bufnr = ev.buf
	local opts = { silent = true, buf = bufnr }

	vim.keymap.set("n", "<leader>gd", fzf("lsp_definitions", { jump_to_single_result = true }), opts)
	vim.keymap.set("n", "<leader>gD", vim.lsp.buf.definition, opts)
	vim.keymap.set("n", "<leader>gS", function()
		vim.cmd("vsplit")
		vim.lsp.buf.definition()
	end, opts)
	vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
	vim.keymap.set("n", "<leader>D", function()
		vim.diagnostic.open_float({ scope = "line" })
	end, opts)
	vim.keymap.set("n", "<leader>d", function()
		vim.diagnostic.open_float({ scope = "cursor" })
	end, opts)
	vim.keymap.set("n", "<leader>nd", function()
		vim.diagnostic.jump({ count = 1 })
	end, opts)
	vim.keymap.set("n", "<leader>pd", function()
		vim.diagnostic.jump({ count = -1 })
	end, opts)
	vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
	vim.keymap.set("n", "<leader>fr", fzf("lsp_references"), opts)
	vim.keymap.set("n", "<leader>ft", fzf("lsp_typedefs"), opts)
	vim.keymap.set("n", "<leader>fs", fzf("lsp_document_symbols"), opts)
	vim.keymap.set("n", "<leader>fw", fzf("lsp_workspace_symbols"), opts)
	vim.keymap.set("n", "<leader>fi", fzf("lsp_implementations"), opts)

	if client:supports_method("textDocument/codeAction", bufnr) then
		vim.keymap.set("n", "<leader>oi", function()
			vim.lsp.buf.code_action({
				context = { only = { "source.organizeImports" }, diagnostics = {} },
				apply = true,
			})
			vim.defer_fn(function()
				format_with_efm(bufnr)
			end, 50)
		end, opts)
	end
end

vim.api.nvim_create_autocmd("LspAttach", { group = augroup, callback = lsp_on_attach })

vim.keymap.set("n", "<leader>q", function()
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Open diagnostic list" })

local blink = require("blink.cmp")
blink.setup({
	keymap = {
		preset = "none",
		["<C-Space>"] = { "show", "hide" },
		["<CR>"] = { "accept", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<Up>"] = { "select_prev", "fallback" },
		["<C-k>"] = { "select_next", "fallback" },
		["<C-j>"] = { "select_prev", "fallback" },
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
	},
	cmdline = {
		keymap = {
			preset = "none",
			["<CR>"] = { "accept", "fallback" },
			["<Down>"] = { "select_next", "fallback" },
			["<Up>"] = { "select_prev", "fallback" },
			["<C-k>"] = { "select_next", "fallback" },
			["<C-j>"] = { "select_prev", "fallback" },
			["<Tab>"] = { "select_next", "fallback" },
			["<S-Tab>"] = { "select_prev", "fallback" },
			["<C-Space>"] = { "show", "hide" },
		},
		completion = {
			menu = { auto_show = true },
			list = { selection = { preselect = false, auto_insert = false } },
		},
	},
	appearance = { nerd_font_variant = "mono" },
	completion = {
		menu = { auto_show = true },
		list = { selection = { preselect = false, auto_insert = false } },
	},
	signature = { enabled = true },
	sources = { default = { "lsp", "path", "buffer", "snippets" } },
	fuzzy = {
		implementation = "prefer_rust",
		prebuilt_binaries = { download = true },
	},
})

vim.lsp.config["*"] = {
	capabilities = blink.get_lsp_capabilities(),
}

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			telemetry = { enable = false },
		},
	},
})

do
	local stylua = require("efmls-configs.formatters.stylua")
	local ruff_lint = require("efmls-configs.linters.ruff")
	local ruff_format = require("efmls-configs.formatters.ruff")
	local prettier_d = require("efmls-configs.formatters.prettier_d")
	local eslint_d = require("efmls-configs.linters.eslint_d")
	local fixjson = require("efmls-configs.formatters.fixjson")
	local shellcheck = require("efmls-configs.linters.shellcheck")
	local shfmt = require("efmls-configs.formatters.shfmt")
	local cpplint = require("efmls-configs.linters.cpplint")
	local clangfmt = require("efmls-configs.formatters.clang_format")
	local go_revive = require("efmls-configs.linters.go_revive")
	local gofumpt = require("efmls-configs.formatters.gofumpt")
	local hadolint = require("efmls-configs.linters.hadolint")

	local languages = {
		c = { clangfmt, cpplint },
		cpp = { clangfmt, cpplint },
		css = { prettier_d },
		dockerfile = { hadolint },
		go = { gofumpt, go_revive },
		html = { prettier_d },
		javascript = { eslint_d, prettier_d },
		javascriptreact = { eslint_d, prettier_d },
		json = { fixjson },
		jsonc = { prettier_d },
		lua = { stylua },
		python = { ruff_lint, ruff_format },
		sh = { shellcheck, shfmt },
		typescript = { eslint_d, prettier_d },
		typescriptreact = { eslint_d, prettier_d },
	}

	vim.lsp.config("efm", {
		filetypes = vim.tbl_keys(languages),
		init_options = { documentFormatting = true },
		settings = { languages = languages },
	})
end

vim.lsp.enable({
	"lua_ls",
	"pyright",
	"bashls",
	"ts_ls",
	"clangd",
	"jsonls",
	"yamlls",
	"docker_language_server",
	"jdtls",
	"texlab",
	"efm",
})

-- ============================================================================
-- FLOATING TERMINAL & CROSS-PLATFORM FILE RUNNER
-- ============================================================================
vim.api.nvim_create_autocmd("TermClose", {
	group = augroup,
	callback = function(args)
		if vim.v.event.status == 0 and vim.api.nvim_buf_is_valid(args.buf) then
			vim.api.nvim_buf_delete(args.buf, { force = true })
		end
	end,
})

vim.api.nvim_create_autocmd("TermOpen", {
	group = augroup,
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.opt_local.signcolumn = "no"
	end,
})

local terminal_state = { buf = nil, win = nil, is_open = false }
local floating_term_augroup = vim.api.nvim_create_augroup("FloatingTermLeave", { clear = true })

local function close_floating_term()
	if terminal_state.is_open and terminal_state.win and vim.api.nvim_win_is_valid(terminal_state.win) then
		vim.api.nvim_win_close(terminal_state.win, false)
		terminal_state.is_open = false
	end
end

local function FloatingTerminal()
	if terminal_state.is_open and terminal_state.win and vim.api.nvim_win_is_valid(terminal_state.win) then
		close_floating_term()
		return
	end

	if not terminal_state.buf or not vim.api.nvim_buf_is_valid(terminal_state.buf) then
		terminal_state.buf = vim.api.nvim_create_buf(false, true)
		vim.bo[terminal_state.buf].bufhidden = "hide"
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	terminal_state.win = vim.api.nvim_open_win(terminal_state.buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
	})

	vim.wo[terminal_state.win].winblend = 0
	vim.wo[terminal_state.win].winhighlight = "Normal:FloatingTermNormal,FloatBorder:FloatingTermBorder"

	if vim.bo[terminal_state.buf].buftype ~= "terminal" then
		vim.fn.jobstart(vim.o.shell, { term = true })
	end

	terminal_state.is_open = true
	vim.cmd("startinsert")

	vim.api.nvim_clear_autocmds({ group = floating_term_augroup })
	vim.api.nvim_create_autocmd("BufLeave", {
		group = floating_term_augroup,
		buf = terminal_state.buf,
		callback = close_floating_term,
		once = true,
	})
end

vim.keymap.set("n", "<leader>R", function()
	vim.cmd("write")
	local ft = vim.bo.filetype
	local sep = is_win and "\\" or "/"
	local raw_dir = vim.fn.expand("%:h")
	local stem = vim.fn.expand("%:t:r")

	local file = vim.fn.shellescape(vim.fn.expand("%"))
	local out = vim.fn.shellescape((is_win and "" or "./") .. vim.fn.expand("%:r") .. (is_win and ".exe" or ""))
	local dir = vim.fn.shellescape(raw_dir)
	local class_name = vim.fn.shellescape(stem)
	local py = is_win and "python " or "python3 "
	local pause_cmd = is_win and " & pause" or [[ ; printf "\nPress Enter to close..."; read _]]

	local tex_cmd = ""
	if ft == "tex" or ft == "plaintex" then
		local raw_build_dir = raw_dir .. sep .. "build"
		vim.fn.mkdir(raw_build_dir, "p")
		local build_dir = vim.fn.shellescape(raw_build_dir)
		local built_pdf = vim.fn.shellescape(raw_build_dir .. sep .. stem .. ".pdf")
		local final_pdf = vim.fn.shellescape(raw_dir .. sep .. stem .. ".pdf")
		local move_pdf = is_win and ("move /Y " .. built_pdf .. " " .. final_pdf)
			or ("mv -f " .. built_pdf .. " " .. final_pdf)
		local open_pdf = is_win and ('start "" ' .. final_pdf) or ("xdg-open " .. final_pdf .. " >/dev/null 2>&1 &")
		tex_cmd = "pdflatex -interaction=nonstopmode -halt-on-error -output-directory="
			.. build_dir
			.. " "
			.. file
			.. " && "
			.. move_pdf
			.. " && "
			.. open_pdf
	end

	local cmds = {
		python = py .. file,
		c = "gcc " .. file .. " -o " .. out .. " && " .. out,
		cpp = "g++ " .. file .. " -o " .. out .. " && " .. out,
		rust = "cargo run",
		go = "go run " .. file,
		javascript = "node " .. file,
		lua = "lua " .. file,
		java = "javac " .. file .. " && java -cp " .. dir .. " " .. class_name,
		tex = tex_cmd,
		plaintex = tex_cmd,
	}
	local cmd = cmds[ft]
	if cmd then
		vim.cmd("split | terminal " .. cmd .. pause_cmd)
		vim.cmd("startinsert")
	else
		print("No run command configured for filetype: " .. ft)
	end
end, { desc = "Save and run current file" })

vim.keymap.set("n", "<leader>t", FloatingTerminal, { silent = true, desc = "Toggle floating terminal" })
-- Double <Esc> so a single <Esc> still reaches the shell (e.g., zsh-vi-mode)
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { silent = true, desc = "Terminal normal mode" })
vim.keymap.set("t", "<C-q>", close_floating_term, { silent = true, desc = "Close floating terminal" })
