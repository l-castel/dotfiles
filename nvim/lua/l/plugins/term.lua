return {
	vim.keymap.set("n", "<C-t>", function()
		local dir = vim.fn.expand("%:p:h")
		os.execute(string.format('tmux split-window -h -c "%s"', dir))
	end, { desc = "Open terminal split in tmux" }),
	vim.keymap.set("n", "<M-h>", ":vertical resize -2<CR>"),
	vim.keymap.set("n", "<M-l>", ":vertical resize +2<CR>"),
	vim.keymap.set("n", "<M-k>", ":resize -2<CR>"),
	vim.keymap.set("n", "<M-j>", ":resize +2<CR>"),
}
