return {

	"nvim-telescope/telescope.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	config = function()
		local telescope = require("telescope")
		local default_color = "vague"
		telescope.setup({
			defaults = {
				preview = { treesitter = true },
				color_devicons = true,
				sorting_strategy = "ascending",
				borderchars = {
					"", -- top
					"", -- right
					"", -- bottom
					"", -- left
					"", -- top-left
					"", -- top-right
					"", -- bottom-right
					"", -- bottom-left
				},
				path_displays = { "smart" },
				layout_config = {
					height = 100,
					width = 400,
					prompt_position = "top",
					preview_cutoff = 40,
				},
			},
		})
	end,
}
