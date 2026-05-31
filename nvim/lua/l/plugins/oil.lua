return {
	"stevearc/oil.nvim",
	lazy = false,
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		require("oil").setup({
			lsp_file_methods = {
				enabled = true,
				timeout_ms = 1000,
				autosave_changes = true,
			},
			columns = {
				"icon",
			},
			float = {
				max_width = 0.3,
				max_height = 0.6,
				border = "rounded",
			},
		})
	end,
}
