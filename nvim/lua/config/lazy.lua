local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'

if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    local yanked_text = vim.fn.getreg('"')
    vim.fn.system('printf "\033]52;c;' .. vim.fn.escape(yanked_text, '\n\r\033') .. '\a"')
  end
})

require('lazy').setup({
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000,
    config = function()
      vim.cmd.colorscheme('catppuccin-mocha')
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
  },
  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    cmd = 'Telescope',
    opts = {
      defaults = {
        layout_config = {
          prompt_position = 'top',
        },
        sorting_strategy = 'ascending',
      },
    },
  },
  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'MunifTanjim/nui.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    lazy = false,
    opts = {
      default_component_configs = {
        git_status = {
          symbols = {
            added = '✚',
            modified = '●',
            deleted = '✖',
            renamed = '➜',
            untracked = '◌',
            staged = '✔',
            conflict = '⚠',
          },
        },
      },
      filesystem = {
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
      },
    },
  },
  {
    'williamboman/mason.nvim',
    cmd = 'Mason',
    build = ':MasonUpdate',
    opts = {},
  },

  {
    'williamboman/mason-lspconfig.nvim',
    dependencies = { 'williamboman/mason.nvim' },
    opts = {
      ensure_installed = {
        'lua_ls',
        'basedpyright',
      },
    },
  },
  {
  'neovim/nvim-lspconfig',
  config = function()
    local capabilities = require('cmp_nvim_lsp').default_capabilities()

    vim.lsp.config('ts_ls', {
      capabilities = capabilities,
    })

    vim.lsp.config('lua_ls', {
      capabilities = capabilities,
      settings = {
        Lua = {
          diagnostics = {
            globals = { 'vim' },
          },
        },
      },
    })

    vim.lsp.config('basedpyright', {
      capabilities = capabilities,
      settings = {
        basedpyright = {
          analysis = {
            typeCheckingMode = 'basic',
            reportUnknownArgumentType = 'warning',
            reportCallIssue = 'warning',
          },
        },
      },
    })

    vim.lsp.config('jdtls', {
      capabilities = capabilities,
      cmd = {
        '/usr/lib/jvm/temurin-21-jdk-amd64/bin/java',
        '-Declipse.application=org.eclipse.jdt.ls.core.id1',
        '-Declipse.product=org.eclipse.jdt.ls.core.product',
        '-Dlog.protocol=true',
        '-Dlog.level=ALL',
        '-Xmx1g',
        '-jar',
        vim.fn.glob(
          vim.fn.stdpath('data')
            .. '/mason/packages/jdtls/plugins/org.eclipse.equinox.launcher_*.jar'
        ),
        '-configuration',
        vim.fn.stdpath('data') .. '/mason/packages/jdtls/config_linux',
        '-data',
        vim.fn.stdpath('cache') .. '/jdtls-workspace',
      },
    })

    vim.lsp.config('rust_analyzer', {
      capabilities = capabilities,
    })

    vim.lsp.enable('ts_ls')
    vim.lsp.enable('lua_ls')
    vim.lsp.enable('basedpyright')
    vim.lsp.enable('jdtls')
    vim.lsp.enable('rust_analyzer')
  end,
},
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
    },
  },
  {
    'nvimtools/none-ls.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
  },
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    config = true,
  },

  {
    'numToStr/Comment.nvim',
    config = true,
  },

  {
    'kylechui/nvim-surround',
    config = true,
  },
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '│' },
        change = { text = '│' },
        delete = { text = '▁' },
        topdelete = { text = '▔' },
        changedelete = { text = '│' },
        untracked = { text = '│' },
      },

      signcolumn = true,
      numhl = false,
      linehl = false,
      word_diff = false,
      watch_gitdir = {
        interval = 1000,
        follow_files = true,
      },
    },
  },
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
  },
  {
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    opts = {
      indent = {
        char = '│',
      },
      scope = {
        enabled = true,
        show_start = false,
        show_end = false,
      },
    },
  },
})
