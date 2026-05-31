local M = {}

function M.toggle()
	local zen = require("zen-mode")
	local is_open = require("zen-mode.view").is_open()

	zen.toggle()

	if is_open then
		vim.cmd("PencilOff")
		vim.opt_local.spell = false
	else
		vim.cmd("PencilSoft")
		vim.opt_local.spell = true
	end
end

return M
