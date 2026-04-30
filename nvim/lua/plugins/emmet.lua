-- ~/.config/nvim/lua/plugins/emmet.lua

return {
  {
    "olrtg/nvim-emmet",
    ft = {
      "html",
      "css",
      "javascript",
      "javascriptreact",
      "typescriptreact",
      "vue",
      "svelte",
      "markdown",
    },
    config = function()
      vim.keymap.set(
        { "n", "v" },
        "<leader>xe",
        require("nvim-emmet").wrap_with_abbreviation,
        { desc = "Emmet wrap with abbreviation" }
      )
    end,
  },
}
