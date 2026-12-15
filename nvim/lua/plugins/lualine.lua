return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		-- Purple for normal mode, matching waybar and the window borders
		local theme = vim.deepcopy(require("lualine.themes.rose-pine"))
		theme.normal.a.bg, theme.visual.a.bg = theme.visual.a.bg, theme.normal.a.bg
		theme.normal.b.fg, theme.visual.b.fg = theme.visual.b.fg, theme.normal.b.fg

		local cmdline = require("kay.cmdline")
		cmdline.setup()

		require("lualine").setup({
			options = {
				theme = theme,
				globalstatus = true, -- one statusline for all windows
				component_separators = "",
				section_separators = { left = "", right = "" },
			},
			sections = {
				lualine_a = { { "mode", icon = "", separator = { left = "" }, right_padding = 2 } },
				lualine_b = {
					{ "branch", icon = "" },
					{ "diff", symbols = { added = " ", modified = " ", removed = " " } },
				},
				lualine_c = {
					-- The command line takes the place of the file name while typing
					{ cmdline.component, cond = cmdline.active, padding = { left = 2, right = 0 } },
					{ "filetype", icon_only = true, cond = cmdline.inactive, padding = { left = 2, right = 0 } },
					{ "filename", path = 1, cond = cmdline.inactive, symbols = { modified = "●", readonly = "󰌾", unnamed = "[No Name]" } },
				},
				lualine_x = {
					{ -- with a hidden command line, show macro recording here
						function()
							return "recording @" .. vim.fn.reg_recording()
						end,
						cond = function()
							return vim.fn.reg_recording() ~= ""
						end,
					},
					{
						"diagnostics",
						symbols = { error = "󰅙 ", warn = "󰀦 ", info = "󰋼 ", hint = "󰌶 " },
					},
					{ "lsp_status", icon = "󰒋", ignore_lsp = { "null-ls" } },
				},
				lualine_y = { "filetype", "progress" },
				lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
			},
			extensions = { "neo-tree", "lazy", "mason", "fugitive" },
		})
	end,
}
