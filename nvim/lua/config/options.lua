local indent_size = 2

vim.opt.expandtab = true
vim.opt.tabstop = indent_size
vim.opt.softtabstop = indent_size
vim.opt.shiftwidth = indent_size

local undo_dir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undo_dir, "p")
vim.opt.undodir = undo_dir .. "//"
vim.opt.undofile = true

local indent_group = vim.api.nvim_create_augroup("UserIndentation", { clear = true })

local function apply_indent_options(buf)
  vim.bo[buf].expandtab = true
  vim.bo[buf].tabstop = indent_size
  vim.bo[buf].softtabstop = indent_size
  vim.bo[buf].shiftwidth = indent_size
end

apply_indent_options(0)

vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  callback = function(event)
    apply_indent_options(event.buf)
  end,
})
