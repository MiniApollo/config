return { -- Plugins that not require much configuration
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = true,
	},
	-- Comment.nvim removed: commenting is built into Neovim (0.10+).
	--   gcc - toggle line, gc{motion} / visual gc - toggle range, gcgc - uncomment block
	{
		"NMAC427/guess-indent.nvim",
		opts = {},
	},
	{ -- Highlight todo, notes, etc in comments
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = { signs = false },
	},
	-- undotree removed: Neovim 0.12 ships its own (:Undotree), enabled in config/settings.lua
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" },
	},
	{
		"j-morano/buffer_manager.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
	},
}
