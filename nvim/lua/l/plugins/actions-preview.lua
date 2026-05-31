return {
	"aznhe21/actions-preview.nvim",
	lazy = true,
	config = function()
		local actions = require("actions-preview")
		actions.setup({
			backend = { "telescope" },
			extensions = { "env" },
			telescope = vim.tbl_extend("force", require("telescope.themes").get_dropdown(), {}),
		})
	end,
}
