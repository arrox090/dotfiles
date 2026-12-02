return {
	{
		"jay-babu/mason-null-ls.nvim",
		dependencies = {
			"mason-org/mason.nvim",
			"nvimtools/none-ls.nvim",
			"nvimtools/none-ls-extras.nvim",
		},
		config = function()
			local null_ls = require("null-ls")

			require("mason-null-ls").setup({
				automatic_installation = false,
				ensure_installed = {
					"ruff", -- Python linter & formatter
					"shfmt", -- Bash formatter
					"shellcheck", -- Bash linter
					"stylua", -- Lua formatter
					"google-java-format", -- Java formatter
					"checkstyle", -- Java linter
					"prettier", -- Markdown, HTML, YAML formatter
					"sql-formatter", -- SQL formatter
					"djlint", -- HTML/Jinja linter & formatter
				},
				handlers = {
					-- Prevent Prettier from fighting Biome over JSON and djlint for html:
					prettier = function()
						null_ls.register(null_ls.builtins.formatting.prettier.with({
							filetypes = { "markdown", "css", "yaml" },
						}))
					end,

					-- Configure shfmt for zsh
					shfmt = function()
						null_ls.register(null_ls.builtins.formatting.shfmt.with({
							filetypes = { "bash", "sh", "zsh" },
						}))
					end,
				},
			})
		end,
	},
	{
		"nvimtools/none-ls.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		config = function()
			local null_ls = require("null-ls")

			null_ls.setup({
				sources = {
					-- Use built-in zsh -n linter:
					null_ls.builtins.diagnostics.zsh,

					-- Security & bug diagnostics on save (disable semgrep for python)
					null_ls.builtins.diagnostics.semgrep.with({
						method = null_ls.methods.DIAGNOSTICS_ON_SAVE,
						disabled_filetypes = { "python" },
					}),
				},
			})

			vim.keymap.set("n", "<leader>nf", function()
				vim.lsp.buf.format({
					filter = function(client)
						return client.name ~= "lua_ls" and client.name ~= "bashls"
					end,
				})
			end, { desc = "Format current buffer" })
		end,
	},
}
