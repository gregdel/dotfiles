require "options"
require "keymaps"
require "plugins"
require "lsp"

vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("vim_help", {}),
    pattern = { "*.txt" },
    callback = function()
        if vim.o.filetype == 'help' then vim.cmd.wincmd("L") end
    end
})

vim.api.nvim_create_autocmd("BufWrite", {
    group = vim.api.nvim_create_augroup("trim_trailing_whitespaces", {}),
    pattern = { "*" },
    callback = function()
      if vim.bo.modifiable and not vim.b.minitrailspace_disable then
        MiniTrailspace.trim()
      end
    end
})

vim.filetype.add({ filename = { OTKfile = "sh" } })
