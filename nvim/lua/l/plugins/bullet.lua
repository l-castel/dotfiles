return {
  'dkarter/bullets.vim',
  lazy = false, -- Load early to handle list wrapping
  ft = { 'markdown', 'text' },
  init = function()
    -- bullets.vim uses its own mapping by default (<C-q>)
    -- but you can remap it to something easier
    vim.g.bullets_set_mappings = 0 
  end,
  config = function()
    vim.keymap.set('n', '<leader>cc', '<Plug>(bullets-toggle-checkbox)')
    vim.keymap.set('v', '<leader>cc', '<Plug>(bullets-toggle-checkbox)')
  end
}
