return {
  -- 1. Twilight: (Keep this simple, ZenMode will call it)
  {
    "folke/twilight.nvim",
    opts = {
      dimming = { alpha = 0.45 },
    },
  },

  -- 2. Zen Mode: Updated to handle Twilight automatically
  {
"folke/zen-mode.nvim",
    opts = {
      window = {
        width = 85,
        -- THIS SECTION FIXES THE SOLID BLOCKS:
        backdrop = 0, -- This sets the opacity of the sides. 0 = fully transparent.
        options = {
          number = false,
          relativenumber = false,
          signcolumn = "no",
        },
      },
      plugins = {
        options = { laststatus = 0 },
        twilight = { enabled = true }, 
      },
      -- Ensure the backdrop highlight doesn't override transparency
      on_open = function(win)
        vim.cmd("hi ZenBg guibg=NONE ctermbg=NONE")
      end,
    },
  },

  -- 3. Prose movement
  { "preservim/vim-pencil" },

  -- 4. The Toggle Logic
  {
    "writing-config",
    dir = vim.fn.stdpath("config"),
    config = function()
      local writing_mode_on = false

      _G.toggle_writing_mode = function()
        writing_mode_on = not writing_mode_on
        
        if writing_mode_on then
          vim.cmd("ZenMode")    -- This now handles Twilight too
          vim.cmd("PencilSoft")
          vim.opt.spell = true
          print("Writing Mode: ON")
        else
          vim.cmd("ZenMode")    -- This turns off Zen + Twilight
          vim.cmd("PencilOff")
          vim.opt.spell = false
          print("Writing Mode: OFF")
        end
      end

      vim.keymap.set("n", "<leader>we", "<cmd>lua toggle_writing_mode()<CR>", { desc = "Toggle Writing Mode" })
    end,
  },
}
