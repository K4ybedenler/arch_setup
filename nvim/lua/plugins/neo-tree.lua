return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
        -- {"3rd/image.nvim", opts = {}}, -- Optional image support in preview window
    },
    config = function()
        require("neo-tree").setup({
            popup_border_style = "rounded",
            default_component_configs = {
                indent = {
                    with_expanders = true,
                    expander_collapsed = "",
                    expander_expanded = "",
                },
                icon = {
                    folder_closed = "󰉋",
                    folder_open = "󰝰",
                    folder_empty = "󰉖",
                },
                modified = { symbol = "●" },
                git_status = {
                    symbols = {
                        added = "",
                        modified = "",
                        deleted = "",
                        renamed = "",
                        untracked = "",
                        ignored = "",
                        unstaged = "󰄱",
                        staged = "󰄲",
                        conflict = "󰀦",
                    },
                },
            },
            window = {
                width = 30,
                mappings = {
                    ["<cr>"] = "open",
                    ["s"] = "open_rightbelow_vs",
                },
            },
            filesystem = {
                filtered_items = {
                    hide_dotfiles = false,
                    hide_gitignored = false,
                    hide_hidden = false,
                },
                follow_current_file = {
                    enabled = true,
                },
                use_libuv_file_watcher = false,
            },
            event_handlers = {
                {
                    event = "neo_tree_buffer_enter",
                    handler = function()
                        vim.opt_local.number = true
                        vim.opt_local.relativenumber = true
                    end,
                },
            },
        })
    end,
}
