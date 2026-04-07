return {
	"epwalsh/obsidian.nvim",
	version = "*",
	ft = "markdown",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	keys = {
		{ "<leader>on", "<cmd>ObsidianNew<cr>", desc = "New note" },
		{ "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", desc = "Open note" },
		{ "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Search vault" },
		{ "<leader>ob", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks" },
		{ "<leader>od", "<cmd>ObsidianToday<cr>", desc = "Daily note" },
		{ "<leader>ot", "<cmd>ObsidianTemplate<cr>", desc = "Insert template" },
	},
	config = function(_, opts)
		require("obsidian").setup(opts)

		-- Only override gf in markdown files (preserves default gf elsewhere)
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			callback = function(ev)
				vim.keymap.set("n", "gf", "<cmd>ObsidianFollowLink<cr>", { buffer = ev.buf, desc = "Follow Obsidian link" })
			end,
		})
	end,
	opts = {
		workspaces = {
			{
				name = "nucleus",
				path = "~/Obsidian/nucleus",
			},
			{
				name = "guides",
				path = "~/Obsidian/guides",
			},
		},
		ui = {
			enable = false,
		},
		templates = {
			folder = "5 - Templates",
			date_format = "%Y-%m-%d",
			time_format = "%H:%M",
		},
	},
}
