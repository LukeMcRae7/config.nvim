return {
	"mfussenegger/nvim-jdtls",
	ft = "java", -- only loads when you open a .java file
	config = function()
		local jdtls = require("jdtls")

		-- Workspace dir — stores per-project jdtls state (like IntelliJ's .idea folder)
		local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
		local workspace_dir = vim.fn.expand("~/.local/share/jdtls-workspace/") .. project_name

		local config = {
			cmd = { vim.fn.expand("~/.local/share/nvim/mason/bin/jdtls"), "-data", workspace_dir },

			-- jdtls will attach to any file inside a project with these markers
			root_dir = vim.fs.dirname(vim.fs.find({
				"gradlew",
				"mvnw",
				"pom.xml",
				"build.gradle",
				".git",
			}, { upward = true })[1]),

			settings = {
				java = {
					-- Auto-format on save
					format = { enabled = true },
					-- Show parameter hints inline
					inlayHints = { parameterNames = { enabled = "all" } },
					-- Code generation templates
					codeGeneration = {
						toString = {
							template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
						},
						useBlocks = true,
					},
				},
			},
		}

		jdtls.start_or_attach(config)

		-- Java-specific keymaps (only active in Java buffers)
		local opts = { buffer = true, silent = true }

		-- Code generation (same as IntelliJ Alt+Insert)
		vim.keymap.set(
			"n",
			"<leader>jo",
			jdtls.organize_imports,
			vim.tbl_extend("force", opts, { desc = "Organize imports" })
		)
		vim.keymap.set(
			"n",
			"<leader>jv",
			jdtls.extract_variable,
			vim.tbl_extend("force", opts, { desc = "Extract variable" })
		)
		vim.keymap.set("v", "<leader>jv", function()
			jdtls.extract_variable(true)
		end, vim.tbl_extend("force", opts, { desc = "Extract variable" }))
		vim.keymap.set(
			"n",
			"<leader>jc",
			jdtls.extract_constant,
			vim.tbl_extend("force", opts, { desc = "Extract constant" })
		)
		vim.keymap.set(
			"n",
			"<leader>jm",
			jdtls.extract_method,
			vim.tbl_extend("force", opts, { desc = "Extract method" })
		)
		vim.keymap.set("v", "<leader>jm", function()
			jdtls.extract_method(true)
		end, vim.tbl_extend("force", opts, { desc = "Extract method" }))

		-- <F4> (already in lsp.lua) opens code actions which includes:
		-- Generate constructor, getters/setters, toString, equals/hashCode, etc.
		-- This is the main IntelliJ-style code generation menu
	end,
}
