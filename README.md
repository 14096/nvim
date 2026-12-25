```text
 ██████   █████ ██████████    ███████    █████   █████ █████ ██████   ██████
 ░██████ ░░███ ░░███░░░░░█  ███░░░░░███ ░░███   ░░███ ░░███ ░░██████ ██████
 ░███░███ ░███  ░███  █ ░  ███     ░░███ ░███    ░███  ░███  ░███░█████░███
 ░███░░███░███  ░██████   ░███      ░███ ░███    ░███  ░███  ░███░░███ ░███
 ░███ ░░██████  ░███░░█   ░███      ░███ ░░███   ███   ░███  ░███ ░░░  ░███
 ░███  ░░█████  ░███ ░   █░░███     ███   ░░░█████░    ░███  ░███      ░███
 █████  ░░█████ ██████████ ░░░███████░      ░░███      █████ █████     █████
░░░░░    ░░░░░ ░░░░░░░░░░    ░░░░░░░         ░░░      ░░░░░ ░░░░░     ░░░░░
```

A Neovim config.

## Requirements

- Neovim 0.13+
- `git`
- A [Nerd Font](https://www.nerdfonts.com/)
- A C compiler and the [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli), to build parsers
- [`ripgrep`](https://github.com/BurntSushi/ripgrep), for text search
- Node.js, for several language servers, Prettier and the JavaScript and Lua debuggers

Optional:

- [`lazygit`](https://github.com/jesseduffield/lazygit), for `<leader>gg`
- [`fd`](https://github.com/sharkdp/fd), for faster file search
- The toolchains for the languages you use

## Install

Back up or remove your current `~/.config/nvim`, then clone the repo:

```sh
git clone https://github.com/14096/nvim ~/.config/nvim
```

Run `nvim` and wait for the plugins, parsers and tools to install.

## Layout

| Path                     | Contents                                       |
| ------------------------ | ---------------------------------------------- |
| `init.lua`               | Entry point                                    |
| `lua/options.lua`        | Editor options                                 |
| `lua/keymaps.lua`        | General key mappings                           |
| `lua/autocommands.lua`   | Autocommands and the `:OpenInExplorer` command |
| `lua/plugin-manager.lua` | lazy.nvim bootstrap and setup                  |
| `lua/plugins/`           | One file per plugin                            |

## Languages

- **Language servers** are installed by Mason. The list is in `lua/plugins/mason-lspconfig.lua`.
- **Formatters** are set per filetype in `lua/plugins/conform.lua`. Some are installed by Mason (`lua/plugins/mason.lua`); the others, such as `rustfmt` and `ocamlformat`, must be on your `PATH`.
- **Treesitter parsers** are listed in `lua/plugins/treesitter.lua`.
- **Debuggers** are configured in `lua/plugins/dap.lua`. They are not installed automatically: use `:Mason`, or install `dlv` and `netcoredbg` yourself.
