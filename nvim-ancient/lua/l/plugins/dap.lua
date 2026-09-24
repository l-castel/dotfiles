local dap_config = require("l.dap")

return {
	{
		"mfussenegger/nvim-dap",
		event = "VeryLazy",
		keys = dap_config.keys,
		dependencies = {
			"williamboman/mason.nvim",
			"jay-babu/mason-nvim-dap.nvim",
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text",
		},
		config = function()
			require("mason-nvim-dap").setup({
				ensure_installed = dap_config.ensure_installed,
				automatic_installation = false,
				handlers = dap_config.handlers(),
			})

			dap_config.setup()
		end,
	},
}
