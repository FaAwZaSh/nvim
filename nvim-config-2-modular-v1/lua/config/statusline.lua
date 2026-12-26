-- Statusline with a coloured mode block. Colours are borrowed from the
-- active colourscheme, so it follows whatever theme you pick.
local mode_names = {
  n = { "NORMAL", "StlNormal" },   i = { "INSERT", "StlInsert" },
  v = { "VISUAL", "StlVisual" },   V = { "V-LINE", "StlVisual" },
  ["\22"] = { "V-BLOCK", "StlVisual" },
  c = { "COMMAND", "StlCommand" }, R = { "REPLACE", "StlReplace" },
  t = { "TERMINAL", "StlInsert" },
}

local function hl_fg(name, fallback)
  local ok, h = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return (ok and h.fg) or fallback
end

local function define_colors()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local fg = normal.bg or 0x000000
  local blocks = {
    StlNormal  = hl_fg("DiagnosticInfo",  0x5f87ff),
    StlInsert  = hl_fg("DiagnosticOk",    0x5faf5f),
    StlVisual  = hl_fg("DiagnosticHint",  0xaf87ff),
    StlCommand = hl_fg("DiagnosticWarn",  0xffaf5f),
    StlReplace = hl_fg("DiagnosticError", 0xff5f5f),
  }
  for name, bg in pairs(blocks) do
    vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = true })
  end
end
define_colors()
-- Colour schemes wipe custom highlights, so redefine after any :colorscheme.
vim.api.nvim_create_autocmd("ColorScheme", { callback = define_colors })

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
vim.opt.statusline = "%!v:lua.Statusline()"
