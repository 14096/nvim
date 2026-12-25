return {
  "willem-j-an/nvim-dap-powershell",
  ft = { "ps1", "powershell" },
  config = function()
    require("dap-powershell").setup {
      include_configs = false,
      pwsh_executable = "pwsh",
      bundle_path = vim.fn.stdpath "data" .. "/mason/packages/powershell-editor-services/PowerShellEditorServices/",
    }
  end,
}
