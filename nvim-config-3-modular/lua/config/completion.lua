-- Autocompletion popup (built-in LSP completion) and its keys.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not (client and client:supports_method("textDocument/completion")) then return end

    -- Servers normally trigger only on . -> ::  We add letters too,
    -- so the popup appears while you type, like an IDE.
    local chars = {}
    for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_.:>"):gmatch(".") do
      chars[#chars + 1] = c
    end
    if client.name == "texlab" then               -- LaTeX commands / arguments
      vim.list_extend(chars, { "\\", "{", ",", "/" })
    end
    client.server_capabilities.completionProvider.triggerCharacters = chars
    vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
  end,
})

-- Tab / Shift-Tab: walk the popup or jump between snippet placeholders.
vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-n>" end
  if vim.snippet.active({ direction = 1 }) then
    vim.schedule(function() vim.snippet.jump(1) end)
    return ""
  end
  return "<Tab>"
end, { expr = true })

vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local pair = line:sub(col, col + 1)
  if pair == "{}" or pair == "()" or pair == "[]" then
    return "<CR><Esc>O"
  end
  return "<CR>"
end, { expr = true })

-- Enter: accept the highlighted item, otherwise a normal newline.
vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true })
