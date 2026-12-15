return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	-- mason puts the tree-sitter CLI on PATH, which is needed to build parsers
	dependencies = { { "williamboman/mason.nvim", opts = {} } },
	config = function()
		-- No-op for parsers that are already installed
		require("nvim-treesitter").install({
			"yaml",
			"javascript",
			"c",
			"cpp",
			"lua",
			"vim",
			"go",
			"gomod",
		})

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("kay_treesitter", { clear = true }),
			callback = function(args)
				-- Only when a parser exists for this filetype
				if not pcall(vim.treesitter.start, args.buf) then
					return
				end
				local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
				if lang and vim.treesitter.query.get(lang, "indents") then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
