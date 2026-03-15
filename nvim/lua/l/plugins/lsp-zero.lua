return {
	-- 1. LSP Zero Core
	{
		"VonHeikemen/lsp-zero.nvim",
		branch = "v3.x",
		lazy = true,
		config = false,
		init = function()
			vim.g.lsp_zero_extend_cmp = 0
			vim.g.lsp_zero_extend_lspconfig = 0
		end,
	},

	-- 2. Mason
	{
		"williamboman/mason.nvim",
		lazy = false,
		opts = { auto_install = true },
		config = function(_, opts)
			require("mason").setup(opts)
			vim.opt.path:append({ "**" })
			vim.opt.suffixesadd = { ".js", ".ts", ".jsx", ".tsx", ".lua", ".py" }
			vim.opt.wildignore:append({ "**/node_modules/**" })
		end,
	},

	-- 3. Autocompletion (The Border Fix is here)
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			{ "L3MON4D3/LuaSnip" },
			{ "saadparwaiz1/cmp_luasnip" },
			{ "rafamadriz/friendly-snippets" },
			{ "hrsh7th/cmp-nvim-lsp" },
		},
		config = function()
			local lsp_zero = require("lsp-zero")
			local cmp = require("cmp")

			lsp_zero.extend_cmp()
			require("luasnip.loaders.from_vscode").lazy_load()

			-- This is the global fix for the square background "bleeding"
			vim.api.nvim_set_hl(0, "NormalFloat", { link = "Normal" })
			vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })

			cmp.setup({
				window = {
					completion = {
						border = "rounded",
						-- 'Normal:Normal' is the key here to stop the square corners
						winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
						col_offset = -3, -- Adjusts the menu slightly for better alignment
						side_padding = 0,
						scrollbar = false,
					},
					documentation = {
						border = "rounded",
						winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
						scrollbar = false,
					},
				},
				formatting = lsp_zero.cmp_format({ details = true }),
				sources = {
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
				},
				mapping = cmp.mapping.preset.insert({
					["<CR>"] = cmp.mapping.confirm({ select = false }),
					["<C-Space>"] = cmp.mapping.complete(),
					["<Tab>"] = cmp.mapping.select_next_item(),
					["<S-Tab>"] = cmp.mapping.select_prev_item(),
					["<C-u>"] = cmp.mapping.scroll_docs(-4),
					["<C-d>"] = cmp.mapping.scroll_docs(4),
				}),
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},
			})
		end,
	},

	-- 4. LSP Configuration
	{
		"neovim/nvim-lspconfig",
		cmd = { "LspInfo", "LspInstall", "LspStart" },
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			{ "williamboman/mason-lspconfig.nvim" },
		},
		config = function()
			local lsp_zero = require("lsp-zero")
			lsp_zero.extend_lspconfig()

			vim.diagnostic.config({
				float = { border = "rounded" },
			})

			lsp_zero.on_attach(function(client, bufnr)
				lsp_zero.default_keymaps({ buffer = bufnr })
				local opts = { buffer = bufnr }

				vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" })
				vim.lsp.handlers["textDocument/signatureHelp"] =
					vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" })

				vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
				vim.keymap.set("n", "gv", function()
					vim.cmd("vsplit")
					vim.lsp.buf.definition()
				end, opts)
			end)

			require("mason-lspconfig").setup({
				ensure_installed = { "ts_ls", "lua_ls" },
				handlers = {
					function(server_name)
						require("lspconfig")[server_name].setup({})
					end,
					lua_ls = function()
						require("lspconfig").lua_ls.setup(lsp_zero.nvim_lua_ls())
					end,
				},
			})
		end,
	},
}
