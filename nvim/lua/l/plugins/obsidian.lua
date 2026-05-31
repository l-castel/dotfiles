return {
	"epwalsh/obsidian.nvim",
	version = "*",
	ft = "markdown",
	dependencies = { "nvim-lua/plenary.nvim" },

	keys = {
		-- navigate
		{ "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", desc = "Open note" },
		{ "<leader>os", "<cmd>ObsidianSearch<cr>",       desc = "Search vault" },
		{ "<leader>ob", "<cmd>ObsidianBacklinks<cr>",    desc = "Backlinks" },
		{ "<leader>oT", "<cmd>ObsidianTags<cr>",         desc = "Search tags" },
		-- create
		{ "<leader>on", "<cmd>ObsidianNew<cr>",          desc = "New note" },
		{ "<leader>od", "<cmd>ObsidianToday<cr>",        desc = "Daily note" },
		{ "<leader>ot", "<cmd>ObsidianTemplate<cr>",     desc = "Insert template" },
		-- edit
		{ "<leader>or", "<cmd>ObsidianRename<cr>",       desc = "Rename note + update links" },
		{ "<leader>ox", "<cmd>ObsidianExtractNote<cr>",  mode = "v", desc = "Extract selection to note" },
		{ "<leader>ol", "<cmd>ObsidianLink<cr>",         mode = "v", desc = "Link selection to note" },
		{ "<leader>oL", "<cmd>ObsidianLinkNew<cr>",      mode = "v", desc = "Link selection to new note" },
		{ "<leader>op", "<cmd>ObsidianPasteImg<cr>",     desc = "Paste image" },
		-- workspace
		{ "<leader>ow", "<cmd>ObsidianWorkspace<cr>",    desc = "Switch workspace" },
		{ "<leader>oO", "<cmd>ObsidianOpen<cr>",         desc = "Open in Obsidian app" },
	},

	config = function(_, opts)
		require("obsidian").setup(opts)

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			callback = function(ev)
				-- gf follows wikilinks
				vim.keymap.set("n", "gf", "<cmd>ObsidianFollowLink<cr>",
					{ buffer = ev.buf, desc = "Follow link" })

				-- <CR> follows link if cursor is on one, otherwise does nothing
				vim.keymap.set("n", "<CR>", function()
					local util = require("obsidian").util
					if util.parse_cursor_link() ~= nil then
						vim.cmd("ObsidianFollowLink")
					end
				end, { buffer = ev.buf, desc = "Follow link" })
			end,
		})
	end,

	opts = {
		workspaces = {
			{ name = "nucleus", path = "~/Obsidian/nucleus" },
			{ name = "guides",  path = "~/Obsidian/guides" },
		},

		-- new notes land in inbox/ by default
		notes_subdir = "inbox",

		daily_notes = {
			folder = "journal",
			date_format = "%Y-%m-%d",
			alias_format = "%B %-d, %Y",
			template = "Daily Note.md",
		},

		templates = {
			folder = "templates",
			date_format = "%Y-%m-%d",
			time_format = "%H:%M",
		},

		attachments = {
			img_folder = "assets",
		},

		-- use telescope for all pickers
		picker = {
			name = "telescope.nvim",
		},

		-- open URLs with macOS `open`
		follow_url_func = function(url)
			vim.fn.jobstart({ "open", url })
		end,

		-- new note filename = title as-is (e.g. "Floyd-Warshall Algorithm")
		note_id_func = function(title)
			return title ~= nil and title or tostring(os.time())
		end,

		-- frontmatter for new notes
		note_frontmatter_func = function(note)
			local out = {
				type = "note",
				status = "seed",
				created = os.date("%Y-%m-%d"),
				related = {},
			}
			-- preserve any existing metadata
			if note.metadata ~= nil then
				for k, v in pairs(note.metadata) do
					out[k] = v
				end
			end
			return out
		end,

		-- [[link]] autocomplete via nvim-cmp
		completion = {
			nvim_cmp = true,
			min_chars = 2,
		},

		-- render-markdown.nvim handles rendering
		ui = { enable = false },
	},
}
