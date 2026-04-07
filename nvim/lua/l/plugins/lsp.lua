return {
	-- Mason: install & manage LSP servers
	{
		"williamboman/mason.nvim",
		lazy = false,
		opts = {},
	},

	-- Native LSP configuration (Neovim 0.12+ — no nvim-lspconfig needed)
	{
		"native-lsp",
		dir = vim.fn.stdpath("config"),
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"williamboman/mason.nvim",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.diagnostic.config({
				virtual_text = true,
				float = { border = "rounded" },
			})

			-- Shared capabilities for all servers
			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			-- Per-server overrides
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

			vim.lsp.enable({ "ts_ls", "lua_ls" })

			-- Custom keymaps (only what's NOT built-in)
			-- Built-in since 0.11: K (hover), gd, gD, grn (rename), gra (code action),
			-- grr (references), gri (implementation), [d/]d (diagnostics)
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(event)
					local opts = { buffer = event.buf }
					-- Signature help on <C-s> (native default, no conflict now)
					vim.keymap.set("n", "<C-s>", function()
						vim.lsp.buf.signature_help()
					end, opts)
					-- Go to definition in vsplit
					vim.keymap.set("n", "gv", function()
						vim.cmd("vsplit")
						vim.lsp.buf.definition()
					end, opts)
				end,
			})
		end,
	},
}
