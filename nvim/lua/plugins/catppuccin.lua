return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      custom_highlights = function(colors)
        return {
          CmpNormal = { bg = colors.mantle },
          CmpBorder = { fg = colors.surface2, bg = colors.mantle },
          CmpSelection = { bg = colors.surface0 },
          CmpDocNormal = { bg = colors.mantle },
          CmpDocBorder = { fg = colors.surface2, bg = colors.mantle },
        }
      end,
      integrations = {
        cmp = true,
        mason = true,
        native_lsp = {
          enabled = true,
        },
        telescope = {
          enabled = true,
        },
        treesitter = true,
      },
    })

    vim.cmd.colorscheme("catppuccin")
  end,
}
