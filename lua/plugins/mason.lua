return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog", "MasonUninstall" },
    config = function()
      require("mason").setup {
        ui = {
          border = "single",
          icons = {
            package_installed = "◍",
            package_pending = "◍",
            package_uninstalled = "◍",
          },
        },
        log_level = vim.log.levels.INFO,
        max_concurrent_installers = 4,
      }
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      local installer = require "mason-tool-installer"
      installer.setup {
        -- avoids loading mason-lspconfig and lspconfig before a file is opened
        integrations = {
          ["mason-lspconfig"] = false,
          ["mason-null-ls"] = false,
          ["mason-nvim-dap"] = false,
        },
        ensure_installed = {
          "beautysh",
          "clang-format",
          "gofumpt",
          "ormolu",
          "prettier",
          "stylua",
        },
      }
      -- its own VimEnter hook has already passed by VeryLazy
      installer.run_on_start()
    end,
  },
}
