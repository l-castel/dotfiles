local map = vim.keymap.set

-- Tab navigation
map("n", "<leader>tn", ":tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", ":tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>to", ":tabonly<CR>", { desc = "Close other tabs" })
map("n", "<Tab>", ":tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", ":tabprevious<CR>", { desc = "Prev tab" })

-- Open current buffer in a new tab
map("n", "<leader>tf", "<C-W>T", { desc = "Move window to new tab" })

local builtin = require("telescope.builtin")
map("n", "<C-f>", builtin.find_files, { desc = "Find files in local folder" })
map("n", "<leader>fg", builtin.live_grep, { desc = "Grep input in root" })
map("n", "<leader>fb", builtin.buffers, { desc = "Find recent files" })
map("n", "<leader>fh", builtin.help_tags, { desc = "Grep help files" })
map("n", "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
map("i", "<C-s>", "<esc><cmd>write<cr>a", { desc = "Save file" })
map("n", "<C-q>", ":q<CR>", { desc = "quit" })
map("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true })

-- obsidian keymaps
map("n", "<leader>on", "<cmd>ObsidianNew<cr>", { desc = "New note" })
map("n", "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", { desc = "Open note" })
map("n", "<leader>os", "<cmd>ObsidianSearch<cr>", { desc = "Search vault" })
map("n", "<leader>ob", "<cmd>ObsidianBacklinks<cr>", { desc = "Backlinks" })
map("n", "<leader>od", "<cmd>ObsidianToday<cr>", { desc = "Daily note" })
map("n", "<leader>ot", "<cmd>ObsidianTemplate<cr>", { desc = "Insert template" })
map("n", "gf", "<cmd>ObsidianFollowLink<cr>", { desc = "Follow link" })
