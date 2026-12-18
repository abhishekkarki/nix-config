return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false,

  config = function()
    require("neo-tree").setup({
      filesystem = {
        filtered_items = {
          hide_dotfiles = false, -- show .gitignore, .env, .github/, etc.
          never_show = { ".git", ".DS_Store" }, -- noise, never useful in the tree
        },
      },
    })
    vim.keymap.set('n', '<C-n>', ':Neotree filesystem reveal toggle left<CR>', {})
  end
}
