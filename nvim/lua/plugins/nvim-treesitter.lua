return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",

  config = function()
    local ts = require("nvim-treesitter")

    ts.setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    -- Language support / parser installation
    ts.install({
      "markdown",
      "markdown_inline",
      "lua",
      "javascript",
      "html",
      "css",
      "c",
      "python",
    })

    -- Highlighting is provided by Neovim core. Indentation stays with
    -- Neovim's filetype indent scripts so indentexpr and indentkeys agree.
    local treesitter_group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })

    vim.api.nvim_create_autocmd("FileType", {
      group = treesitter_group,
      pattern = {
        "markdown",
        "lua",
        "javascript",
        "html",
        "css",
        "c",
        "python",
      },
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
