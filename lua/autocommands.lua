local group = vim.api.nvim_create_augroup("user_autocommands", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(args)
    -- scheduled so it runs after the ftplugins, which set these again
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.bo[args.buf].formatoptions = vim.bo[args.buf].formatoptions:gsub("[cro]", "")
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = group,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  group = group,
  pattern = { "qf", "help", "man", "lspinfo", "spectre_panel" },
  callback = function()
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = true, silent = true })
    vim.opt_local.buflisted = false
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  group = group,
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = false
  end,
})

vim.api.nvim_create_autocmd({ "VimResized" }, {
  group = group,
  callback = function()
    vim.cmd "tabdo wincmd ="
  end,
})

vim.api.nvim_create_autocmd({ "TextYankPost" }, {
  group = group,
  callback = function()
    vim.hl.hl_op { higroup = "Visual", timeout = 200 }
  end,
})

vim.api.nvim_create_autocmd({ "LspAttach" }, {
  group = group,
  pattern = { "*.java" },
  callback = function(args)
    vim.lsp.codelens.enable(true, { bufnr = args.buf })
  end,
})

vim.api.nvim_create_user_command("OpenInExplorer", function()
  local dir = vim.fn.fnamemodify(vim.fn.bufname "%", ":h")
  vim.ui.open(dir)
end, { desc = "Open current buffer's directory in the system file explorer" })

_G.ToggleInlineDiagnostics = function()
  local current = vim.diagnostic.config().virtual_text
  if current then
    vim.diagnostic.config { virtual_text = false }
    vim.notify("Inline diagnostics: off", vim.log.levels.INFO)
  else
    vim.diagnostic.config {
      virtual_text = {
        current_line = false,
        spacing = 4,
        source = "if_many",
        prefix = "●",
      },
    }
    vim.notify("Inline diagnostics: on", vim.log.levels.INFO)
  end
end

local restore_cursor_augroup = vim.api.nvim_create_augroup("restore_cursor_shape_on_exit", { clear = true })

vim.api.nvim_create_autocmd({ "VimLeave" }, {
  group = restore_cursor_augroup,
  desc = "restore the cursor shape on exit of neovim",
  command = "set guicursor=a:hor20",
})

-- vim.api.nvim_create_autocmd("CursorHold", {
-- callback = function()
-- vim.diagnostic.open_float(nil, { focusable = false, source = "if_many" })
-- end,
-- })
