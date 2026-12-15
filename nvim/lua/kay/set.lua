vim.opt.guicursor = ""

vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4

vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
local undodir = os.getenv("HOME") .. "/vim/undodir"
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir
vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50
vim.opt.colorcolumn = "80"

vim.opt.clipboard = "unnamedplus"

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp" },
	callback = function()
		vim.bo.cindent = false
		vim.bo.smartindent = false
	end,
})

-- Start in the project: the git root of the opened file, or its own folder if
-- it isn't in a repo. `nvim some/dir` keeps exactly that folder.
vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		local path = vim.fn.expand("%:p")
		if path == "" then
			return
		end
		local dir = path
		if vim.fn.isdirectory(path) == 0 then
			dir = vim.fs.root(path, ".git") or vim.fs.dirname(path)
		end
		if vim.fn.isdirectory(dir) == 1 then
			vim.api.nvim_set_current_dir(dir)
		end
	end,
})
