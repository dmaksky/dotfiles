require('telescope').setup({
  defaults = {
    color_devicons = false,
  },
  pickers = {
    find_files = {
      disable_devicons = true,
    },
    buffers = {
      disable_devicons = true,
    },
    live_grep = {
      disable_devicons = true,
    },
  },
})

