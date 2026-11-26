local keymap = vim.keymap.set

-- Set leader key early
vim.g.mapleader = " "
-- vim.g.maplocalleader = "\\"

-- Clear search highlights
keymap("n", "<leader>nh", ":nohlsearch<CR>", { desc = "Clear search highlights", noremap = true, silent = true })

-- Toggle text wrapping
keymap("n", "<leader>tw", function()
	vim.wo.wrap = not vim.wo.wrap
	vim.notify("Text wrap: " .. (vim.wo.wrap and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle Text Wrapping" })

-- delete single character without copying into register
keymap("n", "x", '"_x')

-- center screen after these commands
keymap("n", "<C-u>", "<C-u>zz")
keymap("n", "<C-d>", "<C-d>zz")
keymap("n", "n", "nzzzv")
keymap("n", "N", "Nzzzv")

-- exit insert mode
-- keymap("i", "jk", "<ESC>")
-- keymap("t", "jk", "<C-\\><C-n>", { silent = true })

-- Insert empty line below in code files, but keep native Enter in help, quickfix, and command windows
keymap("n", "<CR>", function()
	if vim.bo.buftype ~= "" or vim.bo.filetype == "qf" then
		return "<CR>"
	end
	return "o<ESC>"
end, { expr = true, desc = "Insert blank line below" })

-- Disable accidental command history popup when mistyping :q
keymap("n", "q:", "<nop>", { desc = "Disable accidental q: window" })

-- Go the the previously open file
keymap("n", "<leader><tab>", "<C-^>", { desc = "Go to previous file" })

-- navigate vim panes
keymap("n", "<C-h>", "<C-w>h", { desc = "Go to left split" })
keymap("n", "<C-j>", "<C-w>j", { desc = "Go to below split" })
keymap("n", "<C-k>", "<C-w>k", { desc = "Go to above split" })
keymap("n", "<C-l>", "<C-w>l", { desc = "Go to right split" })

-- Move single line in Normal mode
keymap("n", "]e", "<cmd>m .+1<CR>==", { desc = "Move line down" })
keymap("n", "[e", "<cmd>m .-2<CR>==", { desc = "Move line up" })

-- Move highlighted block in Visual mode
keymap("v", "]e", "<esc><cmd>'<,'>m '>+1<CR>gv=gv", { desc = "Move selection down" })
keymap("v", "[e", "<esc><cmd>'<,'>m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Map U to redo, so its u=undo, U=redo
keymap("n", "U", "<C-r>", { desc = "Redo" })

-- Increment and decrement a number with + and -
vim.keymap.set({ "n", "v" }, "+", "<C-a>", { desc = "Increment number" })
vim.keymap.set({ "n", "v" }, "-", "<C-x>", { desc = "Decrement number" })

-- Handle Option+Backspace (sent by Karabiner Option+Ctrl+O) in Insert and Command modes
vim.keymap.set({ "i", "c" }, "<M-BS>", "<C-w>", { desc = "Delete word backwards" })

-- Smart cc: inherit surrounding indentation on blank lines without flashing
keymap("n", "cc", function()
	if not vim.api.nvim_get_current_line():match("^%s*$") then
		vim.api.nvim_feedkeys("cc", "n", false)
		return
	end

	local row = vim.api.nvim_win_get_cursor(0)[1]
	local indent = -1
	if vim.bo.indentexpr ~= "" then
		vim.v.lnum = row
		local ok, res = pcall(vim.fn.eval, vim.bo.indentexpr)
		if ok and type(res) == "number" then
			indent = res
		end
	elseif vim.bo.cindent then
		indent = vim.fn.cindent(row)
	end
	if indent < 0 then
		local prev = vim.fn.prevnonblank(row - 1)
		indent = prev > 0 and vim.fn.indent(prev) or 0
	end

	local pad = ""
	if indent > 0 then
		pad = vim.bo.expandtab and string.rep(" ", indent)
			or (string.rep("\t", math.floor(indent / vim.bo.tabstop)) .. string.rep(" ", indent % vim.bo.tabstop))
	end
	vim.api.nvim_set_current_line(pad)
	vim.cmd("startinsert!")
end, { desc = "Smart cc inheriting indent on blank lines" })
