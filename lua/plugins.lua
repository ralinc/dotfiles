local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { 'Failed to clone lazy.nvim:\n', 'ErrorMsg' },
      { out, 'WarningMsg' },
      { '\nPress any key to exit...' },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  'christoomey/vim-tmux-navigator',
  'tpope/vim-fugitive',

  {
    'rose-pine/neovim',
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme 'rose-pine'
    end,
  },

  {
    'nvim-lualine/lualine.nvim',
    opts = {
      options = {
        icons_enabled = false,
        theme = 'rose-pine',
        component_separators = '|',
        section_separators = '',
      },
    },
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    opts = {
      formatters_by_ft = {
        cpp = { 'clang-format' },
        css = { 'prettier' },
        go = { 'goimports' },
        graphql = { 'prettier' },
        html = { 'prettier' },
        javascript = { 'prettier' },
        javascriptreact = { 'prettier' },
        json = { 'prettier' },
        jsonc = { 'prettier' },
        lua = { 'stylua' },
        markdown = { 'prettier' },
        python = { 'ruff_format' },
        scss = { 'prettier' },
        sql = { 'sqlfluff' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
        yaml = { 'prettier' },
        zsh = { 'beautysh' },
      },
      format_on_save = {
        timeout_ms = 1000,
        lsp_format = 'fallback',
      },
    },
  },

  {
    'nvim-tree/nvim-tree.lua',
    lazy = true,
    opts = {
      filters = { dotfiles = true },
      view = {
        float = {
          enable = true,
          open_win_config = function()
            local scr_w = vim.opt.columns:get()
            local scr_h = vim.opt.lines:get()
            local win_w = math.floor(scr_w * 0.5)
            local win_h = math.floor(scr_h * 0.7)
            return {
              border = 'rounded',
              relative = 'editor',
              row = (scr_h - win_h) / 2,
              col = (scr_w - win_w) / 2,
              width = win_w,
              height = win_h,
            }
          end,
        },
      },
    },
  },

  {
    'nvim-telescope/telescope.nvim',
    lazy = true,
    init = function()
      local select = vim.ui.select
      vim.ui.select = function(...)
        vim.ui.select = select
        require 'telescope'
        vim.ui.select(...)
      end
    end,
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
    },
    config = function()
      require('telescope').setup {
        defaults = {
          file_ignore_patterns = {
            'go%.sum$',
            'go%.mod$',
            'poetry%.lock$',
            'yarn%.lock$',
            '^public/',
            '^vendor/',
            '^dist/',
            '^design/',
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    dependencies = { 'RRethy/nvim-treesitter-endwise' },
    config = function()
      require('nvim-treesitter').install {
        'bash',
        'css',
        'dockerfile',
        'go',
        'graphql',
        'html',
        'javascript',
        'json',
        'lua',
        'markdown',
        'markdown_inline',
        'python',
        'ruby',
        'scss',
        'sql',
        'toml',
        'tsx',
        'typescript',
        'yaml',
      }
    end,
  },
}, {
  checker = {
    enabled = true,
  },
  rocks = {
    enabled = false,
  },
})
