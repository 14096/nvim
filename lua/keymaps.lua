local keymap = vim.keymap.set
local opts = { silent = true }
vim.g.mapleader = " "

keymap({ "n", "x" }, "<Space>", "<Nop>")
keymap("n", "a", "<Nop>")
keymap("n", "r", "<Nop>")
keymap({ "n", "x" }, "K", "<S-Up>")
keymap({ "n", "x" }, "J", "<S-Down>")
keymap({ "n", "x" }, "<S-l>", "<cmd>bnext<cr>")
keymap({ "n", "x" }, "<S-h>", "<cmd>bprevious<cr>")

keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)

local mc_ns = vim.api.nvim_create_namespace "nvim.multicursor"
keymap("n", "<Esc>", function()
  if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 then
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
end, { silent = true, desc = "Clear multicursors" })

keymap("n", "<leader>mc", "zq*", { remap = true, desc = "Multicursor at every match" })

keymap("n", "<C-Up>", ":resize -2<cr>", opts)
keymap("n", "<C-Down>", ":resize +2<cr>", opts)
keymap("n", "<C-Left>", ":vertical resize -2<cr>", opts)
keymap("n", "<C-Right>", ":vertical resize +2<cr>", opts)

keymap("n", "dw", "diw", opts)

keymap("n", ".", function()
  return require("vim._comment").operator() .. "_"
end, { expr = true, desc = "Toggle comment line" })

keymap("x", ".", function()
  return require("vim._comment").operator()
end, { expr = true, desc = "Toggle comment (visual)" })

keymap("o", ".", function()
  require("vim._comment").textobject()
end, { desc = "Comment textobject" })

local alternates = {
  { "true", "false" },
  { "True", "False" },
  { "TRUE", "FALSE" },
  { "yes", "no" },
  { "Yes", "No" },
  { "YES", "NO" },
  { "enabled", "disabled" },
  { "Enabled", "Disabled" },
  { "ENABLED", "DISABLED" },
  { "on", "off" },
  { "On", "Off" },
  { "ON", "OFF" },
  { "1", "0" },
  { "<", ">" },
  { "(", ")" },
  { "[", "]" },
  { "{", "}" },
  { '"', "'" },
  { "+", "-" },
  { "==", "!=" },
  { "===", "!==" },
  { "&&", "||" },
  { "||", "&&" },
}

local function toggle_alternate()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local word = vim.fn.expand "<cword>"

  for _, pair in ipairs(alternates) do
    for i = 1, 2 do
      local a, b = pair[i], pair[3 - i]
      if word == a and a:match "^%w+$" then
        vim.cmd(("normal! ciw%s"):format(b))
        return
      end
    end
  end

  for _, pair in ipairs(alternates) do
    for i = 1, 2 do
      local a, b = pair[i], pair[3 - i]
      if not a:match "^%w+$" then
        local s, e = line:find(vim.pesc(a), math.max(col - #a, 1), true)
        if s and e and col >= s and col <= e then
          local new_line = line:sub(1, s - 1) .. b .. line:sub(e + 1)
          vim.api.nvim_set_current_line(new_line)
          return
        end
      end
    end
  end

  vim.notify("No alternate found for: " .. word, vim.log.levels.WARN)
end

_G.ToggleAlternate = toggle_alternate
