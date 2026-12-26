-- Which language servers to turn on, plus the keymaps they get.
-- Each server is *defined* in lsp/<name>.lua. To add a language:
--   1. create lsp/<name>.lua  2. add its name + executable below.
local servers = {
  clangd = "clangd", -- C / C++
  pylsp  = "pylsp",  -- Python: completion + diagnostics
  jdtls  = "jdtls",  -- Java
}

-- Only enable a server if its program is installed (no errors otherwise).
for name, exe in pairs(servers) do
  if vim.fn.executable(exe) == 1 then vim.lsp.enable(name) end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then return end

    local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = ev.buf }) end
    map("gd", vim.lsp.buf.definition)           -- go to definition
    map("<leader>f", vim.lsp.buf.format)        -- format the file
    -- built in already: K (hover docs), grn (rename), gra (code action),
    --                   grr (references), <C-w>d (error under cursor)
  end,
})
