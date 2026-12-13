return {
  "nvim-lualine/lualine.nvim",
  opts = function()
    local music = require("music") -- lua/music.lua: now-playing via playerctl
    music.setup()
    return {
      options = {
        theme = "nord",
      },
      sections = {
        -- lualine's default lualine_x, with the now-playing widget in front.
        lualine_x = { { music.status, cond = music.active }, "encoding", "fileformat", "filetype" },
      },
    }
  end,
}
