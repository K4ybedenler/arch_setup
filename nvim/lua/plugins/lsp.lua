return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/nvim-cmp",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- Keybindings
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(event)
					local opts = { buffer = event.buf }
					vim.keymap.set("n", "K", function()
						vim.lsp.buf.hover({ border = "rounded" })
					end, opts)
					vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
					vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
					vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)
					vim.keymap.set({ "n", "x" }, "<F3>", function()
						vim.lsp.buf.format({ async = true })
					end, opts)
				end,
			})

			require("mason").setup()

			-- Defaults for every server. Set before mason-lspconfig enables them.
			vim.lsp.config("*", { capabilities = capabilities })
			vim.lsp.config("lua_ls", {
				settings = { Lua = { diagnostics = { globals = { "vim" } } } },
			})
			vim.lsp.config("dartls", {
				root_markers = { "pubspec.yaml", ".git" },
			})

			-- Installed servers are enabled automatically
			require("mason-lspconfig").setup({
				ensure_installed = { "cmake", "marksman", "yamlls", "lua_ls", "clangd", "gopls" },
			})
			-- Not managed by mason
			vim.lsp.enable("dartls")
		end,
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = { "L3MON4D3/LuaSnip", "saadparwaiz1/cmp_luasnip" },
		config = function()
			local cmp = require("cmp")
			local kind_icons = {
				Text = "󰊄", Method = "󰆧", Function = "󰊕", Constructor = "",
				Field = "󰓹", Variable = "󰫧", Class = "󰲟", Interface = "",
				Module = "󰏗", Property = "󰓹", Unit = "󰑭", Value = "󰎠",
				Enum = "", Keyword = "󰌋", Snippet = "", Color = "󰏘",
				File = "󰈔", Reference = "󰈇", Folder = "󰉋", EnumMember = "",
				Constant = "󰏿", Struct = "󰙅", Event = "", Operator = "󰆕",
				TypeParameter = "󰊄",
			}
			cmp.setup({
				formatting = {
					fields = { "kind", "abbr", "menu" },
					format = function(_, item)
						item.menu = "  " .. item.kind
						item.kind = " " .. (kind_icons[item.kind] or "?") .. " "
						return item
					end,
				},
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},
				mapping = {
					["<C-y>"] = cmp.mapping.confirm({ select = false }),
					["<C-e>"] = cmp.mapping.abort(),
					["<Up>"] = cmp.mapping.select_prev_item({ behavior = "select" }),
					["<Down>"] = cmp.mapping.select_next_item({ behavior = "select" }),
					["<Tab>"] = cmp.mapping.select_next_item({ behavior = "insert" }),
				},
				sources = {
					{ name = "luasnip" },
					{ name = "nvim_lsp" },
					{ name = "buffer" },
				},
				window = {
					completion = cmp.config.window.bordered(),
					documentation = cmp.config.window.bordered(),
				},
			})
		end,
	},
}
