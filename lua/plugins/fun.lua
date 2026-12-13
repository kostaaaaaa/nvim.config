-- Toys. All lazy-loaded: nothing here costs anything until it's used.
return {
  -- Falling leaves/snow/stars on the alpha dashboard, and as an idle screensaver.
  {
    "folke/drop.nvim",
    event = "VimEnter",
    opts = {},
  },

  -- A duck that waddles around the buffer.
  {
    "tamton-aquib/duck.nvim",
    keys = {
      { "<leader>dd", function() require("duck").hatch() end, desc = "Duck: hatch" },
      { "<leader>dk", function() require("duck").cook() end, desc = "Duck: cook" },
      { "<leader>da", function() require("duck").cook_all() end, desc = "Duck: cook all" },
    },
  },

  -- Games to practise motions: :VimBeGood
  { "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
}
