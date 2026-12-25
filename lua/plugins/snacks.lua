-- nested so the nearest directory with any of them wins, instead of .git taking priority
local root_patterns = { { ".git", "Makefile", "package.json" } }

local header = [[
██████   █████ ██████████    ███████    █████   █████ █████ ██████   ██████  
 ░██████ ░░███ ░░███░░░░░█  ███░░░░░███ ░░███   ░░███ ░░███ ░░██████ ██████  
 ░███░███ ░███  ░███  █ ░  ███     ░░███ ░███    ░███  ░███  ░███░█████░███  
 ░███░░███░███  ░██████   ░███      ░███ ░███    ░███  ░███  ░███░░███ ░███  
 ░███ ░░██████  ░███░░█   ░███      ░███ ░░███   ███   ░███  ░███ ░░░  ░███  
 ░███  ░░█████  ░███ ░   █░░███     ███   ░░░█████░    ░███  ░███      ░███  
 █████  ░░█████ ██████████ ░░░███████░      ░░███      █████ █████     █████ 
░░░░░    ░░░░░ ░░░░░░░░░░    ░░░░░░░         ░░░      ░░░░░ ░░░░░     ░░░░░  


]]

local function recent_projects()
  local ret, seen = {}, {}
  local function add(dir)
    if dir and not seen[dir] and vim.fn.isdirectory(dir) == 1 then
      seen[dir] = true
      ret[#ret + 1] = dir
    end
  end
  -- files of this session are not in oldfiles yet
  for _, buf in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if vim.uv.fs_stat(buf.name) then
      add(vim.fs.root(buf.name, root_patterns))
    end
  end
  for _, file in ipairs(vim.v.oldfiles) do
    if vim.uv.fs_stat(file) then
      add(vim.fs.root(file, root_patterns))
    end
  end
  local history = vim.fn.stdpath "data" .. "/project_nvim/project_history"
  if vim.uv.fs_stat(history) then
    local lines = vim.fn.readfile(history)
    for i = #lines, 1, -1 do
      add(lines[i])
    end
  end
  return ret
end

local function float_width()
  return math.min(vim.o.columns, math.max(80, vim.o.columns - 20))
end

local function float_height()
  return math.min(vim.o.lines, math.max(20, vim.o.lines - 10))
end

local function float_win()
  return {
    position = "float",
    relative = "editor",
    width = float_width,
    height = float_height,
    border = "rounded",
    backdrop = false,
    zindex = 50,
    enter = true,
    minimal = true,
    bo = { filetype = "snacks_terminal" },
    wo = { winhighlight = "Normal:Normal,NormalNC:Normal,NormalFloat:Normal,FloatBorder:FloatBorder" },
    keys = {
      q = "hide",
      term_normal = false,
    },
  }
end

local terminals = {}

local function toggle_terminal()
  local id = vim.v.count1
  -- without a count, act on the terminal the cursor is in
  local current = vim.b.snacks_terminal
  if vim.v.count == 0 and current and not current.cmd then
    id = current.id
  end
  local cwd = vim.fn.getcwd()
  local term = terminals[id]
  if not (term and term.win:buf_valid()) then
    local shell = vim.uv.os_uname().sysname == "Windows_NT" and "pwsh" or vim.o.shell
    terminals[id] = { win = Snacks.terminal.open(nil, { shell = shell, cwd = cwd, count = id }), cwd = cwd }
    return
  end
  term.win:toggle()
  if term.win:valid() and term.cwd ~= cwd then
    term.cwd = cwd
    vim.fn.chansend(vim.b[term.win.buf].terminal_job_id, "cd " .. vim.fn.shellescape(cwd) .. "\r")
  end
end

local function set_highlights()
  local links = {
    SnacksPicker = "Normal",
    SnacksPickerBox = "Normal",
    SnacksPickerInput = "Normal",
    SnacksPickerList = "Normal",
    SnacksPickerPreview = "Normal",
    SnacksPickerBorder = "TelescopeResultsBorder",
    SnacksPickerBoxBorder = "TelescopeResultsBorder",
    SnacksPickerInputBorder = "TelescopePromptBorder",
    SnacksPickerListBorder = "TelescopeResultsBorder",
    SnacksPickerPreviewBorder = "TelescopePreviewBorder",
    SnacksPickerTitle = "TelescopePromptBorder",
    SnacksPickerBoxTitle = "TelescopePromptBorder",
    SnacksPickerInputTitle = "TelescopePromptBorder",
    SnacksPickerListTitle = "TelescopeResultsBorder",
    SnacksPickerPreviewTitle = "TelescopePreviewBorder",
    SnacksPickerListCursorLine = "TelescopeSelection",
    SnacksPickerMatch = "Search",
    SnacksPickerDir = "Normal",
    SnacksPickerPrompt = "Identifier",
    SnacksPickerSelected = "Type",
    SnacksDashboardNormal = "Normal",
    SnacksDashboardHeader = "Include",
    SnacksDashboardDesc = "Normal",
    SnacksDashboardKey = "Keyword",
  }
  for group, link in pairs(links) do
    vim.api.nvim_set_hl(0, group, { link = link })
  end
end

return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 900,
  keys = {
    { [[<c-\>]], toggle_terminal, mode = { "n", "i", "t" }, desc = "toggle terminal" },
  },
  opts = {
    animate = { enabled = false },
    bigfile = { enabled = false },
    dim = { enabled = false },
    explorer = { enabled = false },
    gh = { enabled = false },
    gitbrowse = { enabled = false },
    image = { enabled = false },
    indent = { enabled = false },
    input = { enabled = false },
    layout = { enabled = false },
    notifier = { enabled = false },
    profiler = { enabled = false },
    quickfile = { enabled = false },
    scope = { enabled = false },
    scratch = { enabled = false },
    scroll = { enabled = false },
    statuscolumn = { enabled = false },
    toggle = { enabled = false },
    words = { enabled = false },
    zen = { enabled = false },

    dashboard = {
      enabled = true,
      width = 50,
      row = 2,
      col = nil,
      pane_gap = 4,
      autokeys = "1234567890abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
      preset = {
        pick = nil,
        keys = {
          { key = "f", desc = " Find file", action = ":lua Snacks.picker.files()" },
          { key = "n", desc = " New file", action = ":ene | startinsert" },
          { key = "e", desc = " Explorer", action = ":Fyler" },
          { key = "p", desc = " Find project", action = ":lua Snacks.picker.projects()" },
          { key = "r", desc = " Recent files", action = ":lua Snacks.picker.recent()" },
          { key = "t", desc = " Find text", action = ":lua Snacks.picker.grep()" },
          { key = "c", desc = " Config", action = ":e $MYVIMRC" },
          { key = "q", desc = " Quit", action = ":qa" },
        },
        header = header,
      },
      formats = {
        icon = function(item)
          if item.file and item.icon == "file" or item.icon == "directory" then
            return Snacks.dashboard.icon(item.file, item.icon)
          end
          return { item.icon, width = 2, hl = "icon" }
        end,
        footer = { "%s", align = "center" },
        header = { "%s", align = "center" },
        file = function(item, ctx)
          local fname = vim.fn.fnamemodify(item.file, ":~")
          fname = ctx.width and #fname > ctx.width and vim.fn.pathshorten(fname) or fname
          if #fname > ctx.width then
            local dir = vim.fn.fnamemodify(fname, ":h")
            local file = vim.fn.fnamemodify(fname, ":t")
            if dir and file then
              file = file:sub(-(ctx.width - #dir - 2))
              fname = dir .. "/…" .. file
            end
          end
          local dir, file = fname:match "^(.*)/(.+)$"
          return dir and { { dir .. "/", hl = "dir" }, { file, hl = "file" } } or { { fname, hl = "file" } }
        end,
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
      },
      debug = false,
    },

    terminal = {
      win = float_win(),
      shell = nil,
      override = nil,
    },

    lazygit = {
      configure = false,
      args = {},
      config = {
        os = { editPreset = "nvim-remote" },
        gui = { nerdFontsVersion = "3" },
      },
      theme_path = vim.fs.normalize(vim.fn.stdpath "cache" .. "/lazygit-theme.yml"),
      theme = {
        [241] = { fg = "Special" },
        activeBorderColor = { fg = "MatchParen", bold = true },
        cherryPickedCommitBgColor = { fg = "Identifier" },
        cherryPickedCommitFgColor = { fg = "Function" },
        defaultFgColor = { fg = "Normal" },
        inactiveBorderColor = { fg = "FloatBorder" },
        optionsTextColor = { fg = "Function" },
        searchingActiveBorderColor = { fg = "MatchParen", bold = true },
        selectedLineBgColor = { bg = "Visual" },
        unstagedChangesColor = { fg = "DiagnosticError" },
      },
      win = vim.tbl_extend("force", float_win(), { keys = { q = "hide", term_normal = false } }),
    },

    picker = {
      enabled = true,
      prompt = " ",
      focus = "input",
      show_delay = 5000,
      limit_live = 10000,
      ui_select = true,
      layout = {
        cycle = true,
        preset = "telescope",
      },
      layouts = {
        telescope = {
          reverse = true,
          layout = {
            box = "horizontal",
            backdrop = false,
            width = 0.8,
            height = 0.9,
            border = "none",
            {
              box = "vertical",
              { win = "list", title = " Results ", title_pos = "center", border = "rounded" },
              { win = "input", height = 1, border = "rounded", title = " {title} {flags} ", title_pos = "center" },
            },
            -- { win = "preview", title = " {preview} ", title_pos = "center", width = 0.4, border = "rounded" },
          },
          config = function(layout)
            local columns = vim.o.columns
            local width = math.floor(columns * 0.8)
            local preview = width < 150 and math.floor(width * 0.4) or width < 200 and 80 or 120
            if columns < 120 then
              layout.hidden = { "preview" }
            end
            for _, box in ipairs(layout.layout) do
              if box.win == "preview" then
                box.width = preview
              end
            end
          end,
        },
        dropdown = {
          hidden = { "preview" },
          layout = {
            box = "vertical",
            backdrop = false,
            width = 0.5,
            height = 0.5,
            border = "rounded",
            title = " {title} ",
            title_pos = "center",
            { win = "input", height = 1, border = "bottom" },
            { win = "list", border = "none" },
            { win = "preview", height = 0, border = "none" },
          },
        },
        buffers = {
          reverse = true,
          hidden = { "preview" },
          layout = {
            box = "vertical",
            backdrop = false,
            width = 0.5,
            height = 0.2,
            min_height = 6,
            border = "rounded",
            title = " Results ",
            title_pos = "center",
            { win = "list", border = "none" },
            { win = "input", height = 1, border = "top", title = " {title} ", title_pos = "center" },
            { win = "preview", height = 0, border = "none" },
          },
        },
      },
      matcher = {
        fuzzy = true,
        smartcase = true,
        ignorecase = true,
        sort_empty = false,
        filename_bonus = true,
        file_pos = true,
        cwd_bonus = false,
        frecency = false,
        history_bonus = false,
      },
      sort = { fields = { "score:desc", "#text", "idx" } },
      formatters = {
        text = { ft = nil },
        file = {
          filename_first = false,
          truncate = "left",
          min_width = 40,
          filename_only = false,
          icon_width = 2,
          git_status_hl = false,
        },
        selected = { show_always = false, unselected = false },
        severity = { icons = true, level = false, pos = "left" },
      },
      previewers = {
        diff = {
          style = "fancy",
          cmd = { "delta" },
          wo = { breakindent = true, wrap = true, linebreak = true, showbreak = "" },
        },
        git = { args = {} },
        file = { max_size = 1024 * 1024, max_line_length = 500, ft = nil },
        man_pager = nil,
      },
      jump = {
        jumplist = true,
        tagstack = false,
        reuse_win = false,
        close = true,
        match = false,
      },
      toggles = {
        follow = "f",
        hidden = "h",
        ignored = "i",
        modified = "m",
        regex = { icon = "R", value = false },
      },
      win = {
        input = {
          keys = {
            ["/"] = "toggle_focus",
            ["<C-Down>"] = { "history_forward", mode = { "i", "n" } },
            ["<C-Up>"] = { "history_back", mode = { "i", "n" } },
            ["<C-c>"] = { "cancel", mode = "i" },
            ["<C-w>"] = { "<c-s-w>", mode = { "i" }, expr = true, desc = "delete word" },
            ["<CR>"] = { "confirm", mode = { "n", "i" } },
            ["<Down>"] = { "list_down", mode = { "i", "n" } },
            ["<Esc>"] = "cancel",
            ["<S-CR>"] = { { "pick_win", "jump" }, mode = { "n", "i" } },
            ["<S-Tab>"] = { "select_and_prev", mode = { "i", "n" } },
            ["<Tab>"] = { "select_and_next", mode = { "i", "n" } },
            ["<Up>"] = { "list_up", mode = { "i", "n" } },
            ["<a-d>"] = { "inspect", mode = { "n", "i" } },
            ["<a-f>"] = { "toggle_follow", mode = { "i", "n" } },
            ["<a-h>"] = { "toggle_hidden", mode = { "i", "n" } },
            ["<a-i>"] = { "toggle_ignored", mode = { "i", "n" } },
            ["<a-r>"] = { "toggle_regex", mode = { "i", "n" } },
            ["<a-m>"] = { "toggle_maximize", mode = { "i", "n" } },
            ["<a-p>"] = { "toggle_preview", mode = { "i", "n" } },
            ["<a-w>"] = { "cycle_win", mode = { "i", "n" } },
            ["<c-a>"] = { "select_all", mode = { "n", "i" } },
            ["<c-b>"] = { "preview_scroll_up", mode = { "i", "n" } },
            ["<c-d>"] = { "preview_scroll_down", mode = { "i", "n" } },
            ["<c-f>"] = { "preview_scroll_down", mode = { "i", "n" } },
            ["<c-g>"] = { "toggle_live", mode = { "i", "n" } },
            ["<c-j>"] = { "list_down", mode = { "i", "n" } },
            ["<c-k>"] = { "list_up", mode = { "i", "n" } },
            ["<c-n>"] = { "list_down", mode = { "i", "n" } },
            ["<c-p>"] = { "list_up", mode = { "i", "n" } },
            ["<c-q>"] = { "qflist", mode = { "i", "n" } },
            ["<c-s>"] = { "edit_split", mode = { "i", "n" } },
            ["<c-t>"] = { "tab", mode = { "n", "i" } },
            ["<c-u>"] = { "preview_scroll_up", mode = { "i", "n" } },
            ["<c-v>"] = { "edit_vsplit", mode = { "i", "n" } },
            ["<c-r>#"] = { "insert_alt", mode = "i" },
            ["<c-r>%"] = { "insert_filename", mode = "i" },
            ["<c-r><c-a>"] = { "insert_cWORD", mode = "i" },
            ["<c-r><c-f>"] = { "insert_file", mode = "i" },
            ["<c-r><c-l>"] = { "insert_line", mode = "i" },
            ["<c-r><c-p>"] = { "insert_file_full", mode = "i" },
            ["<c-r><c-w>"] = { "insert_cword", mode = "i" },
            ["<c-w>H"] = "layout_left",
            ["<c-w>J"] = "layout_bottom",
            ["<c-w>K"] = "layout_top",
            ["<c-w>L"] = "layout_right",
            ["?"] = "toggle_help_input",
            ["G"] = "list_bottom",
            ["gg"] = "list_top",
            ["j"] = "list_down",
            ["k"] = "list_up",
            ["q"] = "cancel",
          },
          b = { minipairs_disable = true },
        },
        list = {
          keys = {
            ["/"] = "toggle_focus",
            ["<2-LeftMouse>"] = "confirm",
            ["<CR>"] = "confirm",
            ["<Down>"] = "list_down",
            ["<Esc>"] = "cancel",
            ["<S-CR>"] = { { "pick_win", "jump" } },
            ["<S-Tab>"] = { "select_and_prev", mode = { "n", "x" } },
            ["<Tab>"] = { "select_and_next", mode = { "n", "x" } },
            ["<Up>"] = "list_up",
            ["<a-d>"] = "inspect",
            ["<a-f>"] = "toggle_follow",
            ["<a-h>"] = "toggle_hidden",
            ["<a-i>"] = "toggle_ignored",
            ["<a-m>"] = "toggle_maximize",
            ["<a-p>"] = "toggle_preview",
            ["<a-w>"] = "cycle_win",
            ["<c-a>"] = "select_all",
            ["<c-b>"] = "preview_scroll_up",
            ["<c-d>"] = "list_scroll_down",
            ["<c-f>"] = "preview_scroll_down",
            ["<c-j>"] = "list_down",
            ["<c-k>"] = "list_up",
            ["<c-n>"] = "list_down",
            ["<c-p>"] = "list_up",
            ["<c-q>"] = "qflist",
            ["<c-g>"] = "print_path",
            ["<c-s>"] = "edit_split",
            ["<c-t>"] = "tab",
            ["<c-u>"] = "list_scroll_up",
            ["<c-v>"] = "edit_vsplit",
            ["<c-w>H"] = "layout_left",
            ["<c-w>J"] = "layout_bottom",
            ["<c-w>K"] = "layout_top",
            ["<c-w>L"] = "layout_right",
            ["?"] = "toggle_help_list",
            ["G"] = "list_bottom",
            ["gg"] = "list_top",
            ["i"] = "focus_input",
            ["j"] = "list_down",
            ["k"] = "list_up",
            ["q"] = "cancel",
            ["zb"] = "list_scroll_bottom",
            ["zt"] = "list_scroll_top",
            ["zz"] = "list_scroll_center",
          },
          wo = {
            conceallevel = 2,
            concealcursor = "nvc",
            relativenumber = true,
            statuscolumn = "%#SnacksPickerPrompt#%{v:relnum == 0 ? '> ' : '  '}",
          },
        },
        preview = {
          keys = {
            ["<Esc>"] = "cancel",
            ["q"] = "cancel",
            ["i"] = "focus_input",
            ["<a-w>"] = "cycle_win",
          },
        },
      },
      icons = {
        files = { enabled = true, dir = "󰉋 ", dir_open = "󰝰 ", file = "󰈔 " },
        keymaps = { nowait = "󰓅 " },
        tree = { vertical = "│ ", middle = "├╴", last = "└╴" },
        undo = { saved = " " },
        ui = {
          live = "󰐰 ",
          hidden = "h",
          ignored = "i",
          follow = "f",
          selected = "+ ",
          unselected = "  ",
        },
        git = {
          enabled = false,
          commit = "󰜘 ",
          staged = "●",
          added = "",
          deleted = "",
          ignored = " ",
          modified = "○",
          renamed = "",
          unmerged = " ",
          untracked = "?",
        },
        diagnostics = { Error = "E ", Warn = "W ", Hint = "H ", Info = "I " },
        lsp = { unavailable = "", enabled = " ", disabled = " ", attached = "󰖩 " },
        kinds = {
          Array = " ",
          Boolean = "󰨙 ",
          Class = " ",
          Color = " ",
          Control = " ",
          Collapsed = " ",
          Constant = "󰏿 ",
          Constructor = " ",
          Copilot = " ",
          Enum = " ",
          EnumMember = " ",
          Event = " ",
          Field = " ",
          File = " ",
          Folder = " ",
          Function = "󰊕 ",
          Interface = " ",
          Key = " ",
          Keyword = " ",
          Method = "󰊕 ",
          Module = " ",
          Namespace = "󰦮 ",
          Null = " ",
          Number = "󰎠 ",
          Object = " ",
          Operator = " ",
          Package = " ",
          Property = " ",
          Reference = " ",
          Snippet = "󱄽 ",
          String = " ",
          Struct = "󰆼 ",
          Text = " ",
          TypeParameter = " ",
          Unit = " ",
          Unknown = " ",
          Value = " ",
          Variable = "󰀫 ",
        },
      },
      db = { sqlite3_path = nil },
      debug = {
        scores = false,
        leaks = false,
        explorer = false,
        files = false,
        grep = false,
        proc = false,
        extmarks = false,
      },
      sources = {
        files = {
          title = "Find Files",
          finder = "files",
          format = "file",
          show_empty = true,
          hidden = false,
          ignored = false,
          follow = false,
          supports_live = true,
          exclude = { ".git", "node_modules" },
        },
        grep = {
          title = "Live Grep",
          finder = "grep",
          regex = true,
          format = "file",
          show_empty = true,
          live = true,
          supports_live = true,
          exclude = { ".git", "node_modules" },
        },
        recent = {
          title = "Oldfiles",
          finder = "recent_files",
          format = "file",
          filter = {
            paths = {
              [vim.fn.stdpath "data"] = false,
              [vim.fn.stdpath "cache"] = false,
              [vim.fn.stdpath "state"] = false,
            },
          },
        },
        buffers = {
          title = "Buffers",
          finder = "buffers",
          format = "buffer",
          layout = { preset = "buffers" },
          hidden = false,
          unloaded = true,
          current = true,
          sort_lastused = true,
          win = {
            input = { keys = { ["<c-x>"] = { "bufdelete", mode = { "n", "i" } } } },
            list = { keys = { ["dd"] = "bufdelete" } },
          },
        },
        projects = {
          title = "Projects",
          layout = { preset = "telescope", hidden = { "preview" } },
          finder = function()
            return vim.tbl_map(function(dir)
              return { file = dir, text = dir, dir = true }
            end, recent_projects())
          end,
          format = "file",
          confirm = function(picker, item)
            picker:close()
            if item then
              vim.schedule(function()
                vim.fn.chdir(item.file)
                Snacks.picker.files()
              end)
            end
          end,
          matcher = { frecency = false, sort_empty = false, cwd_bonus = false },
          sort = { fields = { "score:desc", "idx" } },
          win = { preview = { minimal = true } },
        },
        diagnostics = {
          title = "Diagnostics",
          finder = "diagnostics",
          format = "diagnostic",
          sort = { fields = { "is_current", "is_cwd", "severity", "file", "lnum" } },
          matcher = { sort_empty = true },
          filter = { cwd = false },
        },
        lsp_symbols = {
          title = "LSP Document Symbols",
          finder = "lsp_symbols",
          format = "lsp_symbol",
          tree = false,
          filter = { default = true, markdown = true, help = true },
        },
        keymaps = {
          title = "Key Maps",
          finder = "vim_keymaps",
          format = "keymap",
          preview = "preview",
          global = true,
          plugs = false,
          ["local"] = true,
          modes = { "n", "i", "c", "x" },
          confirm = function(picker, item)
            picker:norm(function()
              if item then
                picker:close()
                vim.api.nvim_input(item.item.lhs)
              end
            end)
          end,
          actions = {
            toggle_global = function(picker)
              picker.opts.global = not picker.opts.global
              picker:find()
            end,
            toggle_buffer = function(picker)
              picker.opts["local"] = not picker.opts["local"]
              picker:find()
            end,
          },
          win = {
            input = {
              keys = {
                ["<a-g>"] = { "toggle_global", mode = { "n", "i" }, desc = "Toggle Global Keymaps" },
                ["<a-b>"] = { "toggle_buffer", mode = { "n", "i" }, desc = "Toggle Buffer Keymaps" },
              },
            },
          },
        },
        icons = {
          title = "Nerd Icons",
          main = { current = true },
          finder = "icons",
          format = "icon",
          icon_sources = { "nerd_fonts" },
          layout = { preset = "dropdown" },
          confirm = "put",
        },
        select = {
          items = {},
          main = { current = true },
          layout = { preset = "dropdown" },
        },
      },
    },
  },
  config = function(_, opts)
    require("snacks").setup(opts)

    set_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("user_snacks_highlights", { clear = true }),
      callback = set_highlights,
    })

    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("user_project_root", { clear = true }),
      callback = function(args)
        if vim.bo[args.buf].buftype ~= "" or vim.api.nvim_buf_get_name(args.buf) == "" then
          return
        end
        local root = vim.fs.root(args.buf, root_patterns)
        if root and root ~= vim.fn.getcwd() then
          vim.api.nvim_set_current_dir(root)
        end
      end,
    })

    vim.api.nvim_create_autocmd("TermOpen", {
      group = vim.api.nvim_create_augroup("user_terminal_keymaps", { clear = true }),
      pattern = "term://*",
      callback = function(args)
        for _, key in ipairs { "h", "j", "k", "l" } do
          vim.keymap.set("t", "<C-" .. key .. ">", [[<C-\><C-n><C-W>]] .. key, { buffer = args.buf })
        end
      end,
    })
  end,
}
