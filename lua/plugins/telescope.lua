return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "ahmedkhalf/project.nvim",
    "nvim-telescope/telescope-ui-select.nvim",
  },
  config = function()
    local actions = require "telescope.actions"

    local select_one_or_multi = function(prompt_bufnr)
      local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
      local multi = picker:get_multi_selection()
      if not vim.tbl_isempty(multi) then
        require("telescope.actions").close(prompt_bufnr)
        for _, j in pairs(multi) do
          if j.path ~= nil then
            vim.cmd(string.format("%s %s", "edit", j.path))
          end
        end
      else
        require("telescope.actions").select_default(prompt_bufnr)
      end
    end

    require("telescope").setup {
      defaults = {
        prompt_prefix = " ",
        selection_caret = "> ",
        path_display = { "smart" },
        file_ignore_patterns = { ".git/", "node_modules" },
        mappings = {
          i = {
            ["<Down>"] = actions.move_selection_next,
            ["<Up>"] = actions.move_selection_previous,
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<C-x>"] = require("telescope.actions").delete_buffer,
            ["<CR>"] = select_one_or_multi,
          },
        },
      },
      pickers = {
        buffers = {
          layout_strategy = "center",
          previewer = false,
          layout_config = {
            width = 0.5,
            height = 0.2,
            prompt_position = "bottom",
          },
        },
      },
      extensions = {
        ["ui-select"] = {
          require("telescope.themes").get_dropdown {
            layout_config = {
              width = 0.5,
              height = 0.5,
            },
          },
        },
      },
    }

    require("telescope").load_extension "ui-select"
  end,
}
