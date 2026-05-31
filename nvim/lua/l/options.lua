vim.g.mapleader = " "
vim.g.python3_host_prog = vim.fn.exepath("python3")

vim.o.background = "dark"
vim.o.winborder = "rounded"
vim.opt.clipboard = "unnamedplus"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.termguicolors = true
vim.o.timeout = true
vim.o.timeoutlen = 300

-- File navigation (gf, :find, etc.)
vim.opt.path:append({ "**" })
vim.opt.suffixesadd = { ".js", ".ts", ".jsx", ".tsx", ".lua", ".py" }
vim.opt.wildignore:append({ "**/node_modules/**" })
