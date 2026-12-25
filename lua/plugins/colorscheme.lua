return {
  "shaunsingh/nord.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    vim.g.nord_contrast = false
    vim.g.nord_borders = false
    vim.g.nord_disable_background = false
    vim.g.nord_italic = false
    vim.g.nord_uniform_diff_background = true
    vim.g.nord_bold = false
    local function fix_highlights()
      vim.api.nvim_set_hl(0, "Underlined", { underline = false })
      vim.api.nvim_set_hl(0, "UnderlinedSpecial", { underline = false })
    end

    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("user_highlight_fixes", { clear = true }),
      callback = fix_highlights,
    })

    local status_ok, _ = pcall(vim.cmd.colorscheme, "nord")
    if not status_ok then
      return
    end
    fix_highlights()
  end,
}
