return { -- Highlight, edit, and navigate code
	-- NOTE: This is the `main` branch of nvim-treesitter (the rewrite). It only installs
	-- parsers; highlighting/indent are switched on per buffer in the FileType autocmd below.
	-- Installing parsers needs `tree-sitter` CLI, `curl`, `tar` and a C compiler.
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")

		ts.install({
			"bash",
			"c",
			"cpp",
			"rust",
			"cmake",
			"diff",
			"go",
			"java",
			"html",
			"css",
			"javascript",
			"typescript",
			"json",
			"vue",
			"tsx",
			"lua",
			"luadoc",
			"markdown",
			"markdown_inline",
			"query",
			"vim",
			"vimdoc",
			"sql",
			"toml",
			"yaml",
		})

		-- Some languages depend on vim's regex highlighting system for indent rules.
		local regex_indent = { ruby = true }

		local function attach(buf, lang)
			if not pcall(vim.treesitter.start, buf, lang) then
				return false
			end
			if regex_indent[lang] then
				vim.bo[buf].syntax = "on" -- keep regex highlighting alongside treesitter
			else
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
			return true
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
			callback = function(args)
				local buf = args.buf
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang or attach(buf, lang) then
					return
				end
				-- Autoinstall languages that are not installed
				if vim.tbl_contains(ts.get_available(), lang) then
					ts.install(lang):await(function()
						vim.schedule(function()
							if vim.api.nvim_buf_is_valid(buf) then
								attach(buf, lang)
							end
						end)
					end)
				end
			end,
		})
	end,
	-- Built into Neovim 0.12 (no plugin module needed):
	--    - Incremental selection: in visual mode `an` / `in` grow / shrink the selection
	--      (note: mini.ai also maps `an`/`in` as "around/inside next" text objects)
	--    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
	--    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
