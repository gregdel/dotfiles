vim.lsp.config("zls", {
  settings = {
    zls = {
      enable_build_on_save = true,
    },
  },
})

vim.lsp.enable({
  "clangd",
  "gopls",
  "lua_ls",
  "rust_analyzer",
  "ts_ls",
  "zls",
})
