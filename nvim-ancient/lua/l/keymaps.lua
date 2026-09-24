local map = vim.keymap.set
local builtin = require("telescope.builtin")

-- Tab navigation
map("n", "<leader>tn", ":tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", ":tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>to", ":tabonly<CR>", { desc = "Close other tabs" })
map("n", "<Tab>", ":tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", ":tabprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>tf", "<C-W>T", { desc = "Move window to new tab" })

-- Explorer
map("n", "<leader>e", "<Cmd>Oil<CR>", { desc = "Toggle file explorer" })

-- File operations
map("n", "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
map("i", "<C-s>", "<esc><cmd>write<cr>a", { desc = "Save file" })
map("n", "<C-q>", ":q<CR>", { desc = "Quit" })

-- Telescope (deferred require so lazy-loading works)
map("n", "<C-f>", function()
	require("telescope.builtin").find_files()
end, { desc = "Find files" })
map("n", "<leader>fh", function()
	require("telescope.builtin").help_tags()
end, { desc = "Search help tags" })

-- Terminal / window management
map("n", "<C-t>", function()
	local dir = vim.fn.expand("%:p:h")
	os.execute(string.format('tmux split-window -h -c "%s"', dir))
end, { desc = "Open terminal split in tmux" })
map("n", "<M-h>", ":vertical resize -2<CR>", { desc = "Shrink window left" })
map("n", "<M-l>", ":vertical resize +2<CR>", { desc = "Grow window right" })
map("n", "<M-k>", ":resize -2<CR>", { desc = "Shrink window up" })
map("n", "<M-j>", ":resize +2<CR>", { desc = "Grow window down" })

function git_files()
	builtin.find_files({ no_ignore = true })
end

map({ "n" }, "<leader>g", builtin.live_grep, { desc = "Live grep" })
map({ "n" }, "<leader>sg", git_files, { desc = "Find files including ignored" })
map({ "n" }, "<leader>sb", builtin.buffers, { desc = "Search buffers" })
map({ "n" }, "<leader>si", builtin.grep_string, { desc = "Search word under cursor" })
map({ "n" }, "<leader>so", builtin.oldfiles, { desc = "Search recent files" })
map({ "n" }, "<leader>sh", builtin.help_tags, { desc = "Search help tags" })
map({ "n" }, "<leader>sm", builtin.man_pages, { desc = "Search man pages" })
map({ "n" }, "<leader>sr", builtin.lsp_references, { desc = "Search references" })
map({ "n" }, "<leader>sd", builtin.diagnostics, { desc = "Search diagnostics" })
map({ "n" }, "<leader>sT", builtin.lsp_type_definitions, { desc = "Search type definitions" })
map({ "n" }, "<leader>ss", builtin.current_buffer_fuzzy_find, { desc = "Search current buffer" })
map({ "n" }, "<leader>st", builtin.builtin, { desc = "Search Telescope pickers" })
map({ "n" }, "<leader>sk", builtin.keymaps, { desc = "Search keymaps" })
map({ "n" }, "<leader>se", "<cmd>Telescope env<cr>", { desc = "Search environment variables" })
map({ "n" }, "<leader>sa", require("actions-preview").code_actions, { desc = "Preview code actions" })
