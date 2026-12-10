local vimrc = vim.fn.stdpath("config") .. "/initrc.vim"
vim.cmd.source(vimrc)
-- Tabs shows as 3 spaces
vim.o.tabstop = 3
if vim.g.neovide then
  vim.keymap.set('n', '<D-s>', ':w<CR>') -- Save
  vim.keymap.set('v', '<D-c>', '"+y') -- Copy
  vim.keymap.set('n', '<D-v>', '"+P') -- Paste normal mode
  vim.keymap.set('v', '<D-v>', '"+P') -- Paste visual mode
  vim.keymap.set('c', '<D-v>', '<C-R>+') -- Paste command mode
  vim.keymap.set('i', '<D-v>', '<ESC>l"+Pli') -- Paste insert mode
end
-- Allow clipboard copy paste in neovim
vim.api.nvim_set_keymap('', '<D-v>', '+p<CR>', { noremap = true, silent = true})
vim.api.nvim_set_keymap('!', '<D-v>', '<C-R>+', { noremap = true, silent = true})
vim.api.nvim_set_keymap('t', '<D-v>', '<C-R>+', { noremap = true, silent = true})
vim.api.nvim_set_keymap('v', '<D-v>', '<C-R>+', { noremap = true, silent = true})
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)
-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
vim.g.mapleader = "`"
vim.g.maplocalleader = "\\"
-- Setup lazy.nvim
require("lazy").setup({
  spec = {
      -- add your plugins here
      { "catppuccin/nvim", name = "catppuccin", priority = 1000 },
      {"williamboman/mason.nvim"},
      {"williamboman/mason-lspconfig.nvim"},
      {"neovim/nvim-lspconfig"},  -- provides lsp/ configs for vim.lsp.config()
      {'hrsh7th/nvim-cmp'},
      {'hrsh7th/cmp-nvim-lsp'},
      {'sindrets/diffview.nvim'},
      {  'nvim-lualine/lualine.nvim',
         dependencies = { 'nvim-tree/nvim-web-devicons' }
      },
      { 'gen740/SmoothCursor.nvim',
        config = function()
          require('smoothcursor').setup()
        end
      },
      -- uses the fzf binary from Homebrew (brew install fzf)
      {"ibhagwan/fzf-lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
          require("fzf-lua").setup({})
        end
      },
      {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        -- main branch only manages parsers (needs `brew install tree-sitter-cli`);
        -- highlighting is started natively via vim.treesitter.start below
        config = function()
          require('nvim-treesitter').install({
            "c", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline",
            "python", "rust", "typescript", "tsx", "javascript", "svelte",
          })

          -- disable treesitter highlighting for large files
          vim.api.nvim_create_autocmd("BufReadPre", {
            callback = function(args)
              local max_filesize = 100 * 1024 -- 100 KB
              local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
              if ok and stats and stats.size > max_filesize then
                vim.b[args.buf].large_file = true
              end
            end,
          })
          vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
              if not vim.b[args.buf].large_file then
                pcall(vim.treesitter.start, args.buf)
              end
            end,
          })
        end
      }
  },
  install = { colorscheme = { "habamax" } },
  rocks = { enabled = false },  -- no plugin needs luarocks
  checker = { enabled = true },
})
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = {
    "clangd",        -- C/C++
    "rust_analyzer", -- Rust
    "lua_ls",        -- Lua
    "ruff",          -- Python (lint + format)
    "ty",            -- Python (types; Astral, from the uv/ruff authors)
    "ts_ls",         -- TypeScript/JavaScript (needs node + npm)
    "svelte",        -- Svelte (needs node + npm)
  }
})
require('cmp').setup {
  sources = {
    { name = 'nvim_lsp' }
  }
}
local capabilities = require('cmp_nvim_lsp').default_capabilities()

-- LSP configuration (nvim 0.11+ API)
vim.lsp.config('ruff', {
  capabilities = capabilities,
  cmd_env = { RUFF_TRACE = "messages" }
})

vim.lsp.config('ty', {
  capabilities = capabilities,
})

vim.lsp.config('clangd', {
  capabilities = capabilities,
})

vim.lsp.config('ts_ls', {
  autostart = true,
  capabilities = capabilities,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
})

vim.lsp.config('svelte', {
  capabilities = capabilities,
})

-- Enable all LSP servers
vim.lsp.enable({ 'ruff', 'ty', 'clangd', 'rust_analyzer', 'lua_ls', 'ts_ls', 'svelte' })

-- Format with LSP
vim.keymap.set('n', '<leader>f', function()
  vim.lsp.buf.format({ async = true })
end)
require('lualine').setup {
  sections = {
    lualine_c = {{'filename', path = 1}},
  },
}
local ok, _ = pcall(vim.cmd, 'colorscheme catppuccin-mocha')
if not ok then
  vim.cmd 'colorscheme default'
end
