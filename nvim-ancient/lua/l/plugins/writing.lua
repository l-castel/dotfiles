return {
	{
		"folke/zen-mode.nvim",
		dependencies = {
			{
				"folke/twilight.nvim",
				opts = {
					dimming = { alpha = 0.45 },
					treesitter = false,
				},
			},
			"preservim/vim-pencil",
		},
		keys = {
			{
				"<leader>we",
				function()
					require("l.writing").toggle()
				end,
				desc = "Toggle writing mode",
			},
		},
		opts = {
			window = {
				width = 85,
				backdrop = 0,
				options = {
					number = false,
					relativenumber = false,
					signcolumn = "no",
				},
			},
			plugins = {
				options = { laststatus = 0 },
				twilight = { enabled = true },
			},
			on_open = function()
				vim.api.nvim_set_hl(0, "ZenBg", { bg = "NONE", ctermbg = "NONE" })
			end,
		},
	},
}
