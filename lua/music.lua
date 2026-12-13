-- Now-playing widget for lualine + media keys, via playerctl (MPRIS).
-- Works with Spotify, browsers, mpv... Prefers Spotify when several are open.
--
-- No polling: one `playerctl --follow` process sits idle and prints a line only
-- when the track or play/pause state changes. Without playerctl this is a no-op.

local M = {}

local PLAYERS = "--player=spotify,%any"
local MAX_CHARS = 40
local ICONS = { Playing = "󰐊", Paused = "󰏤" }

local text = "" -- what the statusline shows; "" hides the component
local proc

local function render(line)
  local status, artist, title = unpack(vim.split(line, "\t", { plain = true }))
  local icon = ICONS[status]
  if not icon or not title or title == "" then return "" end

  local song = (artist and artist ~= "") and (artist .. " - " .. title) or title
  if vim.fn.strchars(song) > MAX_CHARS then
    song = vim.fn.strcharpart(song, 0, MAX_CHARS - 1) .. "…"
  end
  return icon .. " " .. (song:gsub("%%", "%%%%")) -- a literal % would break the statusline
end

function M.status() return text end
function M.active() return text ~= "" end

local function control(cmd)
  return function() vim.system({ "playerctl", PLAYERS, cmd }) end
end

function M.setup()
  if proc or vim.fn.executable("playerctl") == 0 then return end

  local pending = ""
  proc = vim.system({
    "playerctl", PLAYERS, "--no-messages", "--follow",
    "metadata", "--format", "{{status}}\t{{artist}}\t{{title}}",
  }, {
    stderr = false,
    stdout = function(_, data)
      if not data then return end
      pending = pending .. data
      local last
      for line in pending:gmatch("([^\n]*)\n") do last = line end
      pending = pending:match("[^\n]*$")
      if last == nil then return end

      vim.schedule(function() -- this callback runs outside the main loop
        local new = render(last)
        if new == text then return end
        text = new
        pcall(function() require("lualine").refresh({ place = { "statusline" } }) end)
      end)
    end,
  }, function() proc = nil end)

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("user-music", { clear = true }),
    callback = function()
      if proc then proc:kill("sigterm") end
    end,
  })

  vim.keymap.set("n", "<leader>mp", control("play-pause"), { desc = "Music: play/pause" })
  vim.keymap.set("n", "<leader>mn", control("next"), { desc = "Music: next track" })
  vim.keymap.set("n", "<leader>mb", control("previous"), { desc = "Music: previous track" })
end

return M
