vim.opt_local.expandtab = false
vim.opt_local.softtabstop = 4
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4

-- ALE
-- Compile errors come from gopls
vim.b.ale_linters = {"golangci-lint"}
vim.b.ale_fixers = {"goimports", "gofmt"}
vim.b.ale_go_golangci_lint_options = "-E godot -E revive -E gocritic"
vim.b.ale_go_golangci_lint_package = 1

-- Install or update the Go tools used by the LSP and ALE.
vim.api.nvim_buf_create_user_command(0, "GoUpdateBinaries", function()
  for _, pkg in ipairs({
    "golang.org/x/tools/gopls@latest",
    "golang.org/x/tools/cmd/goimports@latest",
    "github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest",
  }) do
    vim.system({ "go", "install", pkg }, { text = true }, vim.schedule_wrap(function(res)
      if res.code == 0 then
        vim.notify("Installed " .. pkg)
      else
        vim.notify("Failed to install " .. pkg .. ":\n" .. res.stderr, vim.log.levels.ERROR)
      end
    end))
  end
end, { desc = "Install or update gopls, goimports and golangci-lint" })
