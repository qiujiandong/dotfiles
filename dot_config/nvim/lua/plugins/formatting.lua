---@type zpack.Spec[]
local plugins = {}

table.insert(plugins, {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function() require('conform').format { async = true } end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  ---@module 'conform'
  ---@type conform.setupOpts
  opts = {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- You can specify filetypes to autoformat on save here:
      local enabled_filetypes = {
        lua = true,
        -- python = true,
      }
      if enabled_filetypes[vim.bo[bufnr].filetype] then
        return { timeout_ms = 500 }
      else
        return nil
      end
    end,
    default_format_opts = {
      lsp_format = 'fallback',
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = {
      c = { 'clang-format' },
      lua = { 'stylua' },
      yaml = { 'yamlfmt' },
      rust = { 'rustfmt' },
      -- Conform can also run multiple formatters sequentially
      python = { 'isort', 'black' },
      json = { 'jq' },
      -- You can use 'stop_after_first' to run the first available formatter from the list
      javascript = { 'prettier', 'prettierd', stop_after_first = true },
      proto = { 'buf' },
      verilog = { 'verible' },
      systemverilog = { 'verible' },
    },
  },
})

return plugins
