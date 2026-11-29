---@type zpack.Spec
return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile' },
  config = function()
    local lint = require 'lint'

    lint.linters_by_ft = {
      markdown = { 'markdownlint' },
      rst = { 'rstcheck', 'sphinx-lint' },
    }

    vim.api.nvim_create_autocmd('BufWritePost', {
      group = vim.api.nvim_create_augroup('lint', { clear = true }),
      callback = function() lint.try_lint() end,
    })
  end,
}
