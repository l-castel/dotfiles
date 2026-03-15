return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")

			telescope.setup({
				defaults = {
					-- FIX: Added the 's' to wrap_results
					wrap_results = true,
					layout_strategy = "vertical",
					layout_config = {
						vertical = {
							width = 0.9,
							height = 0.9,
							preview_cutoff = 10,
						},
					},
					mappings = {
						i = {
							["<esc>"] = actions.close,
							["<C-Down>"] = actions.cycle_history_next,
							["<C-Up>"] = actions.cycle_history_prev,
						},
					},
				},
				pickers = {
					diagnostics = {
						-- Specific tweak for diagnostics to see more text
						path_display = { "tail" },
					},
					buffers = {
						sort_mru = true,
						ignore_current_buffer = true,
					},
				},
			})

			telescope.load_extension("fzf")
		end,

		keys = {
			-- Files & Buffers
			{ "<leader><space>", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
			{ "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find filenames" },
			{ "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },

			-- Search / Grep
			{ "<leader>fw", "<cmd>Telescope live_grep<cr>", desc = "Grep files" },
			{ "<leader>fc", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Grep this file" },
			{
				"<leader>fb",
				function()
					require("telescope.builtin").live_grep({ grep_open_files = true })
				end,
				desc = "Grep open files",
			},

			-- LSP & Diagnostics
			{ "<leader>ld", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
			{
				"<leader>ls",
				function()
					local ok, aerial = pcall(require, "aerial")
					if ok then
						require("telescope").extensions.aerial.aerial()
					else
						require("telescope.builtin").lsp_document_symbols()
					end
				end,
				desc = "Search symbols",
			},

			-- Misc
			{ "<leader>fm", "<cmd>Telescope marks<cr>", desc = "Marks" },
			{ "<leader>:", "<cmd>Telescope command_history<cr>", desc = "Cmd history" },
		},
	},
}
