local map = vim.keymap.set

-- Tab navigation
map("n", "<leader>tn", ":tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", ":tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>to", ":tabonly<CR>", { desc = "Close other tabs" })
map("n", "<Tab>", ":tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", ":tabprevious<CR>", { desc = "Prev tab" })
map("n", "<leader>tf", "<C-W>T", { desc = "Move window to new tab" })

-- File operations
map("n", "<C-w>", "<cmd>write<cr>", { desc = "Save file" })
map("i", "<C-w>", "<esc><cmd>write<cr>a", { desc = "Save file" })
map("n", "<C-q>", ":q<CR>", { desc = "Quit" })

-- Telescope (deferred require so lazy-loading works)
map("n", "<C-f>", function() require("telescope.builtin").find_files() end, { desc = "Find files in local folder" })
map("n", "<leader>fh", function() require("telescope.builtin").help_tags() end, { desc = "Grep help files" })

-- Terminal / window management
map("n", "<C-t>", function()
	local dir = vim.fn.expand("%:p:h")
	os.execute(string.format('tmux split-window -h -c "%s"', dir))
end, { desc = "Open terminal split in tmux" })
map("n", "<M-h>", ":vertical resize -2<CR>", { desc = "Shrink window left" })
map("n", "<M-l>", ":vertical resize +2<CR>", { desc = "Grow window right" })
map("n", "<M-k>", ":resize -2<CR>", { desc = "Shrink window up" })
map("n", "<M-j>", ":resize +2<CR>", { desc = "Grow window down" })
