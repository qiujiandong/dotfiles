---@type zpack.Spec[]
local plugins = {}

local lsp_config = {
  'neovim/nvim-lspconfig',
  lazy = false,
  dependencies = {
    { 'mason-org/mason.nvim', priority = 100, opts = {} },
    {
      'mason-org/mason-lspconfig.nvim',
      priority = 50,
      opts = {
        automatic_enable = {
          exclude = { 'verible' },
        },
      },
    },
    { 'WhoIsSethDaniel/mason-tool-installer.nvim', opts = {} },
    -- Useful status updates for LSP.
    { 'j-hui/fidget.nvim', opts = {} },
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

        -- Rename the variable under your cursor.
        map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

        -- Execute a code action, usually your cursor needs to be on top of an error
        -- or a suggestion from your LSP for this to activate.
        map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
        map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

        -- The following two autocommands are used to highlight references of the
        -- word under your cursor when your cursor rests there for a little while.
        --    See `:help CursorHold` for information about when this is executed
        --
        -- When you move your cursor, the highlights will be cleared (the second autocommand).
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
          local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })

          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })

          vim.api.nvim_create_autocmd('LspDetach', {
            group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
            callback = function(event2)
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
            end,
          })
        end

        -- The following code creates a keymap to toggle inlay hints in your
        -- code, if the language server you are using supports them
        --
        -- This may be unwanted, since they displace some of your code
        if client and client:supports_method('textDocument/inlayHint', event.buf) then
          map(
            '<leader>th',
            function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end,
            '[T]oggle Inlay [H]ints'
          )
        end
      end,
    })

    local vue_language_server_path = vim.fn.stdpath 'data'
      .. '/mason/packages/vue-language-server'
      .. '/node_modules/@vue/language-server'

    -- Enable the following language servers
    --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
    --  See `:help lsp-config` for information about keys and how to configure
    ---@type table<string, vim.lsp.Config>
    local servers = {
      clangd = {
        cmd = {
          'clangd',
          '--query-driver=**/*gcc,**/*g++,**/*c++,**/*cc',
          '--clang-tidy',
          '--header-insertion=never',
        },
        filetypes = { 'c', 'cpp' },
      },
      -- gopls = {},
      pyright = {},
      rust_analyzer = {},
      -- stylua = {}, -- Used to format Lua code
      -- Special Lua Config, as recommended by neovim help docs
      lua_ls = {
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
              path ~= vim.fn.stdpath 'config'
              and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
            then
              return
            end
          end

          local library = { vim.env.VIMRUNTIME, '${3rd}/luv/library' }
          for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
            local path = plugin.path .. '/lua'
            if vim.fn.isdirectory(path) == 1 then library[#library + 1] = path end
          end

          client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua --[[@as table]], {
            runtime = {
              version = 'LuaJIT',
              path = { 'lua/?.lua', 'lua/?/init.lua' },
            },
            workspace = {
              checkThirdParty = false,
              library = library,
            },
          })
        end,
        ---@type lspconfig.settings.lua_ls
        settings = {
          Lua = {
            format = { enable = false }, -- Disable formatting (formatting is done by stylua)
          },
        },
      },

      -- buf config
      buf_ls = {},

      -- json lsp
      jsonls = {
        settings = {
          json = {
            schemaDownload = { enable = false },
            schemas = {},
            validate = { enable = true },
          },
        },
      },
      yamlls = {},
      vue_ls = {},
      vtsls = {
        settings = {
          vtsls = {
            tsserver = {
              globalPlugins = {
                {
                  name = '@vue/typescript-plugin',
                  location = vue_language_server_path,
                  languages = { 'vue' },
                  configNamespace = 'typescript',
                },
              },
            },
          },
        },
        filetypes = {
          'typescript',
          'javascript',
          'javascriptreact',
          'typescriptreact',
          'vue',
        },
      },
      eslint = {},
      qmlls = {},
      slang_server = {},
    }

    -- Ensure the servers and tools above are installed
    --
    -- To check the current status of installed tools and/or manually install
    -- other tools, you can run
    --    :Mason
    --
    -- You can press `g?` for help in this menu.
    local ensure_installed = vim.tbl_keys(servers or {})
    vim.list_extend(ensure_installed, {
      -- You can add other tools here that you want Mason to install
      -- format
      -- 'stylua' -- used in lua
      'isort', -- python formatter
      'black', -- python formatter
      'clang-format', -- Used to format C/C++ code
      'prettier', -- used in front-end develop
      'verible', -- used in verilog/systemverilog
      -- lint
      'markdownlint',
      -- lsp
      'copilot-language-server',
    })

    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    for name, server in pairs(servers) do
      vim.lsp.config(name, server)
      vim.lsp.enable(name)
    end
  end,
}

table.insert(plugins, lsp_config)

return plugins
