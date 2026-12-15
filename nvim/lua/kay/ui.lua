-- Look and feel that doesn't belong to a plugin
vim.opt.cursorline = true
vim.opt.showmode = false -- lualine shows the mode
vim.opt.laststatus = 3
vim.opt.cmdheight = 0 -- command line only appears when used, so the bar sits at the bottom
vim.opt.showcmd = false -- don't show pressed keys
vim.opt.pumheight = 12
vim.opt.fillchars = { eob = " ", fold = " ", diff = "╱" }
vim.opt.list = true
vim.opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }

local signs = {
	[vim.diagnostic.severity.ERROR] = "󰅙",
	[vim.diagnostic.severity.WARN] = "󰀦",
	[vim.diagnostic.severity.INFO] = "󰋼",
	[vim.diagnostic.severity.HINT] = "󰌶",
}
vim.diagnostic.config({
	signs = { text = signs },
	virtual_text = { prefix = "●", spacing = 4 },
	float = { border = "rounded", source = true },
	severity_sort = true,
})
