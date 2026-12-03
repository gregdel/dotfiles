local severity = vim.diagnostic.severity
vim.diagnostic.config({
  virtual_text = {
    source = true,
  },
  signs = {
    text = {
      [severity.ERROR] = "",
      [severity.WARN] = "",
      [severity.INFO] = "",
      [severity.HINT] = "",
    },
  },
})

-- Disable mouse
vim.opt.mouse = ""

-- Show the filename in the window titlebar
vim.opt.title = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- No swap files
vim.opt.swapfile = false

-- Don't try to highlight lines longer than 800 characters.
vim.opt.synmaxcol = 800

-- Indentation
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.linebreak = true

vim.opt.signcolumn = "yes"

-- No automatic wrapping while typing
vim.opt.formatoptions = "cqj"

-- Scrolloff
vim.opt.scrolloff = 5

-- More natural splits
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.diffopt:append("vertical")

-- Treesitter folding, everything open by default
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99

-- Floating windows border
vim.opt.winborder = "rounded"

-- List
vim.opt.listchars = "tab:▸ ,eol:¬,trail:·"

-- vim-latex-live-preview
vim.g.livepreview_previewer = "zathura"
