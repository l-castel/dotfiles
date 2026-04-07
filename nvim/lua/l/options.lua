vim.g.mapleader = " "
vim.g.python3_host_prog = "/opt/homebrew/bin/python3"

vim.o.background = "dark"
vim.o.winborder = "rounded"
vim.opt.clipboard = "unnamedplus"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.termguicolors = true

-- File navigation (gf, :find, etc.)
vim.opt.path:append({ "**" })
vim.opt.suffixesadd = { ".js", ".ts", ".jsx", ".tsx", ".lua", ".py" }
vim.opt.wildignore:append({ "**/node_modules/**" })
