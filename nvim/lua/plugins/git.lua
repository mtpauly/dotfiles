return {
  {
    'tpope/vim-fugitive',
    config = function()
      -- Open gitcommit in vertical split
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'gitcommit',
        callback = function()
          vim.cmd.wincmd("L")
        end,
      })

      -- Open files from fugitive in vertical split
      vim.api.nvim_create_autocmd('BufWinEnter', {
        callback = function()
          local prev_ft = vim.fn.getbufvar('#', '&filetype')
          if prev_ft == 'fugitive' then
            vim.cmd.wincmd("L")
          end
        end,
      })

      -- Set keybinds
      vim.keymap.set('n', '<leader>gs', '<cmd>0G<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>gb', '<cmd>G blame<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>gD', function()
        vim.cmd('Gvdiffsplit')
        vim.cmd('normal! zR') -- Open the context folds by default
      end, { noremap = true })
      vim.keymap.set('n', '<leader>gl', '<cmd>0G log --stat --max-count=100<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>go', '<cmd>.GBrowse!<cr>', { noremap = true })
    end,
  },
  { 'tpope/vim-rhubarb' },
  {
    'lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup({
        signs = {
          add = { text = '+' },
          change = { text = '~' },
          delete = { text = '-' },
          topdelete = { text = '-' },
          changedelete = { text = '~' },
          untracked = { text = '+' },
        },
        signs_staged = {
          add = { text = 'A' },
          change = { text = 'C' },
          delete = { text = 'D' },
          topdelete = { text = 'D' },
          changedelete = { text = 'C' },
          untracked = { text = 'A' },
        },
        attach_to_untracked = true,
      })

      vim.keymap.set('n', '<leader>gi', function()
        vim.cmd('Gitsigns toggle_linehl')
        vim.cmd('Gitsigns toggle_word_diff')
      end, { noremap = true })
      vim.keymap.set('n', '<leader>gq', '<cmd>Gitsigns setqflist all<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>gh', '<cmd>Gitsigns setqflist<cr>', { noremap = true })
    end
  },
  {
    "sindrets/diffview.nvim",
    config = function()
      local file_panel_width
      if vim.o.columns < 150 then
        file_panel_width = 25
      elseif vim.o.columns < 280 then
        file_panel_width = 35
      else
        file_panel_width = 50
      end

      require('diffview').setup({
        use_icons = false,
        file_panel = {
          listing_style = 'tree',
          tree_options = {
            folder_statuses = 'only_folded',
          },
          win_config = {
            position = "left",
            width = file_panel_width,
          },
        },
        keymaps = {
          view = {
          },
          file_panel = {
            { 'n', 'cc',        '<cmd>Git commit<cr>',                          { desc = 'git commit' } },
            { 'n', 'ca',        '<cmd>Git commit --amend<cr>',                  { desc = 'git commit --amend' } },
            { 'n', 'ce',        '<cmd>Git commit --amend --no-edit<cr>',        { desc = 'git commit --amend --no-edit' } },
            { 'n', '<leader>e', require("diffview.config").actions.focus_entry, { desc = 'focus entry' } },
          },
        },
      })

      vim.keymap.set('n', '<leader>gd', '<cmd>DiffviewOpen<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>gf', '<cmd>DiffviewFileHistory %<cr>', { noremap = true })
      vim.keymap.set('n', '<leader>gc', '<cmd>DiffviewClose<cr>', { noremap = true })
    end,
  },
}
