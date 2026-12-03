-- ALE only formats, rust-analyzer runs clippy (see lsp.lua)
vim.b.ale_linters = {}
vim.b.ale_fixers = {"rustfmt"}
