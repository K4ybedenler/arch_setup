-- Transparent background so kitty's opacity shows through
return {
	"rose-pine/neovim",
	name = "rose-pine",
	lazy = false,
	priority = 1000,
	config = function()
		require("rose-pine").setup({
			variant = "main",
			styles = { bold = true, italic = true, transparency = true },
			highlight_groups = {
				CursorLine = { bg = "iris", blend = 10 },
				CursorLineNr = { fg = "iris", bold = true },
				ColorColumn = { bg = "iris", blend = 6 },
				Visual = { bg = "iris", blend = 25 },
				WinSeparator = { fg = "highlight_med" },
				FloatBorder = { fg = "iris" },
				FloatTitle = { fg = "gold", bold = true },

				-- Completion menu
				Pmenu = { fg = "subtle", bg = "surface" },
				PmenuSel = { fg = "text", bg = "highlight_med", bold = true },

				-- Telescope
				TelescopeBorder = { fg = "iris" },
				TelescopeTitle = { fg = "gold", bold = true },
				TelescopePromptPrefix = { fg = "iris" },
				TelescopeSelection = { fg = "text", bg = "iris", blend = 20 },
				TelescopeMatching = { fg = "gold", bold = true },

				-- File tree
				NeoTreeDirectoryIcon = { fg = "iris" },
				NeoTreeDirectoryName = { fg = "text" },
				NeoTreeRootName = { fg = "gold", bold = true },
				NeoTreeIndentMarker = { fg = "highlight_med" },
				NeoTreeExpander = { fg = "muted" },
				NeoTreeModified = { fg = "gold" },

				-- Indent guides
				IblIndent = { fg = "highlight_med" },
				IblScope = { fg = "iris" },
			},
		})
		vim.cmd.colorscheme("rose-pine")
	end,
}
