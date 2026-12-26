local files
vim.api.nvim_create_autocmd("CmdlineEnter", {
  pattern = ":", callback = function() files = nil end,   -- rescan next time
})
function _G.FuzzyFind(arg, _)
  files = files or vim.fn.systemlist(
    vim.fn.executable("rg") == 1 and "rg --files --hidden -g '!.git'"
    or "find . -type f -not -path '*/.git/*'")
  return arg == "" and files or vim.fn.matchfuzzy(files, arg)
end
vim.o.findfunc = "v:lua.FuzzyFind"
vim.opt.wildmode = "noselect:lastused,full"
vim.opt.wildoptions:append({ "pum", "fuzzy" })
vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = ":",
  callback = function()
    if vim.fn.getcmdline():match("^find %S%S") then vim.fn.wildtrigger() end
       end,
})
