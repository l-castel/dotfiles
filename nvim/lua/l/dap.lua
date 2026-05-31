local M = {}

-- Add or remove adapter names here to change language support.
M.ensure_installed = {
	"bash",
	"codelldb",
	"delve",
	"js",
	"php",
	"python",
}

M.keys = {
	{
		"<F5>",
		function()
			require("dap").continue()
		end,
		desc = "Debug continue",
	},
	{
		"<F9>",
		function()
			require("dap").toggle_breakpoint()
		end,
		desc = "Debug breakpoint",
	},
	{
		"<F10>",
		function()
			require("dap").step_over()
		end,
		desc = "Debug step over",
	},
	{
		"<F11>",
		function()
			require("dap").step_into()
		end,
		desc = "Debug step into",
	},
	{
		"<F12>",
		function()
			require("dap").step_out()
		end,
		desc = "Debug step out",
	},
	{
		"<leader>dc",
		function()
			require("dap").continue()
		end,
		desc = "Debug continue",
	},
	{
		"<leader>dr",
		function()
			require("dap").run_last()
		end,
		desc = "Debug run last",
	},
	{
		"<leader>dp",
		function()
			require("dap").pause()
		end,
		desc = "Debug pause",
	},
	{
		"<leader>dt",
		function()
			require("dap").terminate()
		end,
		desc = "Debug terminate",
	},
	{
		"<leader>db",
		function()
			require("dap").toggle_breakpoint()
		end,
		desc = "Debug breakpoint",
	},
	{
		"<leader>dB",
		function()
			vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
				if condition and condition ~= "" then
					require("dap").set_breakpoint(condition)
				end
			end)
		end,
		desc = "Debug conditional breakpoint",
	},
	{
		"<leader>dl",
		function()
			vim.ui.input({ prompt = "Log point message: " }, function(message)
				if message and message ~= "" then
					require("dap").set_breakpoint(nil, nil, message)
				end
			end)
		end,
		desc = "Debug log point",
	},
	{
		"<leader>dx",
		function()
			require("dap").clear_breakpoints()
		end,
		desc = "Debug clear breakpoints",
	},
	{
		"<leader>do",
		function()
			require("dap").step_over()
		end,
		desc = "Debug step over",
	},
	{
		"<leader>di",
		function()
			require("dap").step_into()
		end,
		desc = "Debug step into",
	},
	{
		"<leader>dO",
		function()
			require("dap").step_out()
		end,
		desc = "Debug step out",
	},
	{
		"<leader>du",
		function()
			require("dapui").toggle()
		end,
		desc = "Debug toggle UI",
	},
	{
		"<leader>de",
		function()
			require("dapui").eval()
		end,
		mode = { "n", "v" },
		desc = "Debug eval",
	},
}

local function mason_bin(executable)
	return vim.fn.stdpath("data") .. "/mason/bin/" .. executable
end

local function mason_package(package, ...)
	return table.concat({ vim.fn.stdpath("data"), "mason", "packages", package, ... }, "/")
end

local function executable_or(defaults)
	for _, executable in ipairs(defaults) do
		local path = vim.fn.exepath(executable)
		if path ~= "" then
			return path
		end
	end

	return defaults[1]
end

local function input_args()
	return vim.split(vim.fn.input("Args: "), " +", { trimempty = true })
end

local function input_program()
	return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
end

local function setup_signs()
	vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
	vim.fn.sign_define(
		"DapBreakpointCondition",
		{ text = "◆", texthl = "DiagnosticSignWarn", linehl = "", numhl = "" }
	)
	vim.fn.sign_define(
		"DapBreakpointRejected",
		{ text = "", texthl = "DiagnosticSignWarn", linehl = "", numhl = "" }
	)
	vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DiagnosticSignInfo", linehl = "", numhl = "" })
	vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticSignHint", linehl = "Visual", numhl = "" })
end

local function setup_ui(dap, dapui)
	dapui.setup({
		expand_lines = false,
		layouts = {
			{
				elements = {
					{ id = "scopes", size = 0.45 },
					{ id = "breakpoints", size = 0.2 },
					{ id = "stacks", size = 0.2 },
					{ id = "watches", size = 0.15 },
				},
				position = "left",
				size = 48,
			},
			{
				elements = {
					{ id = "repl", size = 0.5 },
					{ id = "console", size = 0.5 },
				},
				position = "bottom",
				size = 12,
			},
		},
	})

	require("nvim-dap-virtual-text").setup({
		commented = true,
		highlight_changed_variables = true,
		show_stop_reason = true,
	})

	dap.listeners.before.attach.dapui = function()
		dapui.open()
	end
	dap.listeners.before.launch.dapui = function()
		dapui.open()
	end
	dap.listeners.before.event_terminated.dapui = function()
		dapui.close()
	end
	dap.listeners.before.event_exited.dapui = function()
		dapui.close()
	end
end

local function setup_js(dap)
	local filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }
	local js_debug = mason_bin("js-debug-adapter")

	for _, adapter in ipairs({ "pwa-node", "pwa-chrome", "node-terminal" }) do
		dap.adapters[adapter] = {
			type = "server",
			host = "127.0.0.1",
			port = "${port}",
			executable = {
				command = js_debug,
				args = { "${port}" },
			},
		}
	end

	local configurations = {
		{
			type = "pwa-node",
			request = "launch",
			name = "Node: current file",
			program = "${file}",
			cwd = "${workspaceFolder}",
			sourceMaps = true,
			console = "integratedTerminal",
		},
		{
			type = "pwa-node",
			request = "launch",
			name = "Node: current file (args)",
			program = "${file}",
			cwd = "${workspaceFolder}",
			args = input_args,
			sourceMaps = true,
			console = "integratedTerminal",
		},
		{
			type = "pwa-node",
			request = "attach",
			name = "Node: attach to process",
			processId = require("dap.utils").pick_process,
			cwd = "${workspaceFolder}",
		},
		{
			type = "pwa-chrome",
			request = "launch",
			name = "Chrome: launch browser",
			url = function()
				return vim.fn.input("URL: ", "http://localhost:3000")
			end,
			webRoot = "${workspaceFolder}",
		},
	}

	for _, filetype in ipairs(filetypes) do
		dap.configurations[filetype] = configurations
	end
end

local function setup_lua(dap)
	local interpreter = executable_or({ "luajit", "lua" })

	dap.adapters["lua-local"] = {
		type = "executable",
		command = "node",
		args = {
			mason_package("local-lua-debugger-vscode", "extension", "extension", "debugAdapter.js"),
		},
		enrich_config = function(config, on_config)
			if not config["program"] then
				config.program = {
					lua = interpreter,
					file = "${file}",
				}
			end
			on_config(config)
		end,
	}

	dap.configurations.lua = {
		{
			type = "lua-local",
			request = "launch",
			name = "Lua: current file",
			cwd = "${workspaceFolder}",
			args = {},
			scriptFiles = { "**/*.lua" },
		},
		{
			type = "lua-local",
			request = "launch",
			name = "Lua: current file (args)",
			cwd = "${workspaceFolder}",
			args = input_args,
			scriptFiles = { "**/*.lua" },
		},
		{
			type = "lua-local",
			request = "launch",
			name = "Lua: custom executable",
			program = {
				command = executable_or({ "lua", "luajit" }),
			},
			cwd = "${workspaceFolder}",
			args = input_args,
			scriptFiles = { "**/*.lua" },
		},
	}
end

local function setup_defaults()
	local dap = require("dap")
	local dapui = require("dapui")

	dap.defaults.fallback.switchbuf = "useopen,uselast"
	dap.defaults.fallback.terminal_win_cmd = "belowright split | resize 12"

	setup_signs()
	setup_ui(dap, dapui)
	setup_js(dap)
	setup_lua(dap)
end

local function ensure_mason_package(package_name)
	local ok, registry = pcall(require, "mason-registry")
	if not ok then
		return
	end

	local function install()
		if not registry.has_package(package_name) then
			return
		end

		local package = registry.get_package(package_name)
		if not package:is_installed() and not package:is_installing() then
			package:install()
		end
	end

	registry.refresh(vim.schedule_wrap(install))
end

function M.handlers()
	return {
		function(config)
			require("mason-nvim-dap").default_setup(config)
		end,
		python = function(config)
			config.adapters = {
				type = "executable",
				command = mason_bin("debugpy-adapter"),
			}
			config.configurations = {
				{
					type = "python",
					request = "launch",
					name = "Python: current file",
					program = "${file}",
					pythonPath = executable_or({ "python3", "python" }),
					console = "integratedTerminal",
				},
				{
					type = "python",
					request = "launch",
					name = "Python: module",
					module = function()
						return vim.fn.input("Module: ")
					end,
					pythonPath = executable_or({ "python3", "python" }),
					console = "integratedTerminal",
				},
				{
					type = "python",
					request = "attach",
					name = "Python: attach to process",
					processId = require("dap.utils").pick_process,
					pythonPath = executable_or({ "python3", "python" }),
				},
			}
			require("mason-nvim-dap").default_setup(config)
		end,
		codelldb = function(config)
			config.configurations = {
				{
					name = "LLDB: launch",
					type = "codelldb",
					request = "launch",
					program = input_program,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
					args = {},
					console = "integratedTerminal",
				},
				{
					name = "LLDB: launch (args)",
					type = "codelldb",
					request = "launch",
					program = input_program,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
					args = input_args,
					console = "integratedTerminal",
				},
			}
			require("mason-nvim-dap").default_setup(config)
		end,
	}
end

function M.setup()
	ensure_mason_package("local-lua-debugger-vscode")
	setup_defaults()
end

return M
