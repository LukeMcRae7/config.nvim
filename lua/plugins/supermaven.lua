return {
	"supermaven-inc/supermaven-nvim",
	event = "InsertEnter",
	config = function()
		require("supermaven-nvim").setup({
			keymaps = {
				accept_suggestion = "<Tab>", -- Tab accepts full suggestion
				clear_suggestion = "<C-]>", -- dismiss suggestion
				accept_word = "<C-j>", -- accept just the next word
			},
			ignore_filetypes = { "TelescopePrompt" },
			color = {
				suggestion_color = "#6c7086", -- subtle gray ghost text
			},
			log_level = "off",
			disable_inline_completion = false,
			disable_keymaps = false,
		})
	end,
}
