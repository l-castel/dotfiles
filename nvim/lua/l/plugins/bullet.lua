return {
	"dkarter/bullets.vim",
	ft = { "markdown", "text" },
	init = function()
		vim.g.bullets_set_mappings = 0
	end,
	config = function()
		vim.keymap.set("n", "<leader>cc", "<Plug>(bullets-toggle-checkbox)", { desc = "Toggle checkbox" })
		vim.keymap.set("v", "<leader>cc", "<Plug>(bullets-toggle-checkbox)", { desc = "Toggle checkbox" })
	end,
}
