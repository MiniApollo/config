return {
	-- Main LSP Configuration
	-- nvim-lspconfig now only provides server configs (cmd, filetypes, root markers),
	-- the setup itself is done with the built-in vim.lsp.config / vim.lsp.enable.
	"neovim/nvim-lspconfig",
	dependencies = {
		-- Automatically install LSPs and related tools to stdpath for Neovim
		-- Mason must be loaded before its dependents so we need to set it up here.
		-- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
		{ "mason-org/mason.nvim", opts = {} },
		"mason-org/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",

		-- Useful status updates for LSP.
		{ "j-hui/fidget.nvim", opts = {} },

		-- Allows extra capabilities provided by blink.cmp
		"saghen/blink.cmp",
	},
	config = function()
		-- Built-in LSP keymaps (no need to set them, Neovim provides these):
		--   grn  rename              gra  code action
		--   grx  run codelens        K    hover
		--   <C-s> (insert) signature help
		-- The ones below override the built-in versions with Telescope pickers.
		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
			callback = function(event)
				local map = function(keys, func, desc, mode)
					mode = mode or "n"
					vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
				end

				local builtin = require("telescope.builtin")

				map("grr", builtin.lsp_references, "[G]oto [R]eferences")

				map("gri", builtin.lsp_implementations, "[G]oto [I]mplementation")

				map("grd", builtin.lsp_definitions, "[G]oto [D]efinition")

				map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

				map("gO", builtin.lsp_document_symbols, "Open Document Symbols")

				map("gW", builtin.lsp_dynamic_workspace_symbols, "Open Workspace Symbols")

				map("grt", builtin.lsp_type_definitions, "[G]oto [T]ype Definition")

				-- The following code creates a keymap to toggle inlay hints in your
				-- code, if the language server you are using supports them
				--
				-- This may be unwanted, since they displace some of your code
				local client = vim.lsp.get_client_by_id(event.data.client_id)
				if client and client:supports_method("textDocument/inlayHint", event.buf) then
					map("<leader>th", function()
						vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
					end, "[T]oggle Inlay [H]ints")
				end
			end,
		})

		-- Diagnostic Config
		-- See :help vim.diagnostic.Opts
		vim.diagnostic.config({
			severity_sort = true,
			float = { source = "if_many" }, -- border comes from 'winborder'
			underline = { severity = vim.diagnostic.severity.ERROR },
			signs = vim.g.have_nerd_font and {
				text = {
					[vim.diagnostic.severity.ERROR] = "󰅚 ",
					[vim.diagnostic.severity.WARN] = "󰀪 ",
					[vim.diagnostic.severity.INFO] = "󰋽 ",
					[vim.diagnostic.severity.HINT] = "󰌶 ",
				},
			} or {},
			virtual_text = {
				source = "if_many",
				spacing = 2,
			},
		})

		-- Capabilities for every server (blink.cmp completion features)
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities(),
		})

		-- Servers to install with mason, and any settings overriding the lspconfig defaults
		local servers = {
			lua_ls = {
				-- cmd = { ... },
				-- filetypes = { ... },
				settings = {
					Lua = {
						completion = {
							callSnippet = "Replace",
						},
					},
				},
			},
		}

		for name, config in pairs(servers) do
			vim.lsp.config(name, config)
		end

		local ensure_installed = vim.tbl_keys(servers)
		vim.list_extend(ensure_installed, {
			"stylua", -- Used to format Lua code
		})
		require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

		-- Calls vim.lsp.enable() for every server installed through Mason
		require("mason-lspconfig").setup({
			ensure_installed = {}, -- installs are handled by mason-tool-installer above
			automatic_enable = true,
		})
	end,
}
