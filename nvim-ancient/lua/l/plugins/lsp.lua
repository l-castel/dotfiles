return {
	{
		"williamboman/mason.nvim",
		lazy = false,
		opts = {},
	},
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = false,
		dependencies = {
			"williamboman/mason.nvim",
			"neovim/nvim-lspconfig",
			"hrsh7th/cmp-nvim-lsp",
		},
		opts = {},
		config = function(_, opts)
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.diagnostic.config({
				virtual_text = true,
				float = { border = "rounded" },
			})

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						workspace = {
							checkThirdParty = false,
							library = { vim.env.VIMRUNTIME },
						},
					},
				},
			})

			require("mason-lspconfig").setup(opts)

			local group = vim.api.nvim_create_augroup("l-lsp-attach", { clear = true })
			vim.api.nvim_create_autocmd("LspAttach", {
				group = group,
				callback = function(event)
					local map_opts = { buffer = event.buf }
					vim.keymap.set("i", "<C-k>", function()
						vim.lsp.buf.signature_help()
					end, map_opts)
					vim.keymap.set("n", "<leader>ls", function()
						vim.lsp.buf.signature_help()
					end, map_opts)
					vim.keymap.set("n", "gv", function()
						vim.cmd("vsplit")
						vim.lsp.buf.definition()
					end, map_opts)
				end,
			})
		end,
	},
}
