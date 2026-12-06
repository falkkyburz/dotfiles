-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

---@module 'lazy'
---@type LazySpec
return {
  'nvim-neo-tree/neo-tree.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons', -- not strictly required, but recommended
    'MunifTanjim/nui.nvim',
  },
  lazy = false,
  keys = {
    { '<leader>e', '<cmd>Neotree toggle<CR>', desc = 'Toggle file sidebar', silent = true },
    { '\\', ':Neotree reveal<CR>', desc = 'NeoTree reveal', silent = true },
  },
  ---@module 'neo-tree'
  ---@type neotree.Config
  opts = {
    close_if_last_window = true,
    window = {
      position = 'left',
      width = 32,
      mappings = {
        ['<space>'] = 'none', -- Keep Space available as the leader key.
      },
    },
    filesystem = {
      use_libuv_file_watcher = true, -- Refresh when files change outside Neovim.
      follow_current_file = { enabled = true },
      bind_to_cwd = true,
      window = {
        mappings = {
          ['h'] = 'close_node',
          ['l'] = function(state)
            local node = state.tree:get_node()
            if node.type == 'directory' and node:is_expanded() then
              vim.cmd('normal! j')
            else
              state.commands.open(state)
            end
          end,
          ['\\'] = 'close_window',
        },
      },
    },
  },
}
