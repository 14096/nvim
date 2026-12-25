return {
  "14096/runway.nvim",
  cmd = { "Runway", "RunwayLast", "RunwayToggle", "RunwayStop" },
  keys = {
    { "<leader>rr", "<cmd>Runway<cr>", desc = "run task" },
    { "<leader>ro", "<cmd>RunwayToggle<cr>", desc = "toggle task output" },
  },
  opts = {
    keys = { pick = false, last = false, toggle = false },
    terminal = {
      position = "float",
      size = 0.3,
      focus = true,
    },
  },
}
