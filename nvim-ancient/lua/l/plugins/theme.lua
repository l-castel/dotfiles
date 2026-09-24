return {
	"webhooked/kanso.nvim",
	lazy = false,
	priority = 1000,
	config = function(_, opts)
		require("kanso").setup({
			transparent = true,
		})
		vim.cmd("colorscheme kanso")
	end,
}
