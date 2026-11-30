vim.filetype.add({
	pattern = {
		[".*/templates/.*%.yaml"] = "helm",
		[".*/templates/.*%.yml"] = "helm",
		[".*/templates/.*%.tpl"] = "helm",
		["helmfile%.yaml"] = "helm",
		[".*/helmfile%.yaml"] = "helm",
		[".*/helmfile%.d/.*%.yaml"] = "helm",
	},
})

-- vim.api.nvim_create_autocmd("BufWritePre", {
-- 	pattern = "*",
-- 	callback = function(args)
-- 		require("conform").format({ bufnr = args.buf })
-- 	end,
-- })
--
-- highlight on yank
local group = vim.api.nvim_create_augroup("DotfilesCore", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.hl.on_yank()
	end,
})


vim.api.nvim_create_autocmd("QuickFixCmdPost", {
	group = group,
	callback = function()
		vim.cmd([[Trouble qflist open]])
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	pattern = "*",
	callback = function(args)
		local bufnr = args.buf
		local lsp = require("config.lsp")
		lsp.lsp_on_attach(nil, bufnr)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		-- Enable LSP-based folding if supported.
		if client:supports_method('textDocument/foldingRange', bufnr) then
			vim.wo.foldmethod = 'expr'
			vim.wo.foldexpr = 'v:lua.vim.lsp.foldexpr()'
			vim.wo.foldtext = 'v:lua.vim.lsp.foldtext()'
		end
	end,
})


-- https://github.com/neovim/neovim/issues/28692
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	desc = 'Enable treesitter-based features for supported filetypes',
	callback = function(args)
		local bufnr = args.buf
		local filetype = args.match
		local lang = vim.treesitter.language.get_lang(filetype)
		local ok, available = pcall(vim.treesitter.language.add, lang or "")
		if lang and ok and available then
			-- Highlighting
			vim.treesitter.start(bufnr, lang)
			-- Folds
			vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
			vim.wo[0][0].foldmethod = 'expr'
			-- vim.opt.foldmethod = "expr"
			-- vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
			-- Indentation
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			-- vim.print("Treesitter enabled for " .. filetype .. " (" .. lang .. ")")
		end
	end,
})

vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
	group = group,
	desc = 'Enable foldcolumn for normal files',
	pattern = '*',
	callback = function()
		if vim.bo.buftype == '' then
			vim.wo.foldcolumn = '1'
		else
			vim.wo.foldcolumn = '0'
		end
	end,
})
