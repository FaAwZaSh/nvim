local map = vim.keymap.set
local function ctx()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  return line, col
end

-- ( [ {  → insert both, cursor in the middle; typing the closer steps over it
for open, close in pairs({ ["("] = ")", ["["] = "]", ["{"] = "}" }) do
  map("i", open, open .. close .. "<Left>")
  map("i", close, function()
    local line, col = ctx()
    if line:sub(col + 1, col + 1) == close then return "<Right>" end
    return close
  end, { expr = true })
end

-- quotes: pair them, but not right after a word character (so don't stays don't)
for _, q in ipairs({ '"', "'", "`" }) do
  map("i", q, function()
    local line, col = ctx()
    if line:sub(col + 1, col + 1) == q then return "<Right>" end
    if line:sub(col, col):match("[%w_]") then return q end
    return q .. q .. "<Left>"
  end, { expr = true })
end

-- Backspace between an empty pair deletes both
map("i", "<BS>", function()
  local line, col = ctx()
  local pair = line:sub(col, col + 1)
  if pair == "()" or pair == "[]" or pair == "{}" or pair == '""'
     or pair == "''" or pair == "``" then
    return "<BS><Del>"
  end
  return "<BS>"
end, { expr = true })
