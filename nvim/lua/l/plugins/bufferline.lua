return {
	"akinsho/bufferline.nvim",
	version = "*",
	dependencies = "nvim-tree/nvim-web-devicons",
	opts = {
		options = {
			mode = "tabs", -- show actual vim tabs, not buffers
			-- separator_style = "tabs",
			show_buffer_close_icons = true,
			show_close_icon = false,
		},
	},
}
