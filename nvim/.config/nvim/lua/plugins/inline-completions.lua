local state_file = vim.fn.stdpath("state") .. "/ai_provider"
local is_mac = vim.uv.os_uname().sysname == "Darwin"
local llama_host = is_mac and "100.90.1.10" or "127.0.0.1"

local function get_ai_provider()
	local f = io.open(state_file, "r")
	if not f then
		return "copilot"
	end
	local val = f:read("*l")
	f:close()
	return val == "llama" and "llama" or "copilot"
end

local function set_ai_provider(provider)
	local f = io.open(state_file, "w")
	if f then
		f:write(provider)
		f:close()
	end
end

return {
	{
		"ggml-org/llama.vim",
		event = { "BufReadPre", "BufNewFile" },
		init = function()
			vim.g.llama_config = {
				endpoint_fim = "http://" .. llama_host .. ":8012/infill",
				enable_at_startup = get_ai_provider() == "llama",
				auto_fim = true,
				show_info = 0,
				keymap_fim_trigger = "",
				keymap_fim_accept_full = "<C-f>",
				keymap_fim_accept_line = "<C-y>",
				keymap_fim_accept_word = "",
				keymap_fim_next = "",
				keymap_fim_prev = "",
				keymap_debug_toggle = "",
				keymap_inst_trigger = "",
				keymap_inst_rerun = "",
				keymap_inst_continue = "",
				keymap_inst_accept = "",
				keymap_inst_cancel = "",
			}
		end,
		config = function()
			vim.api.nvim_set_hl(0, "llama_hl_fim_hint", { link = "Comment" })

			-- Persistent switch between Copilot and local llama.vim
			vim.keymap.set("n", "<leader>ta", function()
				if get_ai_provider() == "llama" then
					set_ai_provider("copilot")
					vim.cmd("LlamaDisable")
					pcall(function()
						vim.cmd("Copilot enable")
					end)
					vim.notify("AI: Copilot enabled (saved)", vim.log.levels.INFO)
				else
					set_ai_provider("llama")
					pcall(function()
						vim.cmd("Copilot disable")
					end)
					vim.cmd("LlamaEnable")
					vim.notify("AI: llama.vim (local 7B) enabled (saved)", vim.log.levels.INFO)
				end
			end, { desc = "AI: switch between Copilot and llama.vim" })
		end,
	},
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = "InsertEnter",
		config = function()
			require("copilot").setup({
				panel = { enabled = false },
				suggestion = {
					enabled = true,
					auto_trigger = true,
					hide_during_completion = true,
					keymap = {
						accept = "<C-f>",
						accept_line = "<C-y>",
						accept_word = false,
						next = false,
						prev = false,
						dismiss = false,
					},
				},
				filetypes = {
					markdown = false,
					yaml = false,
				},
			})

			if get_ai_provider() == "llama" then
				vim.cmd("Copilot disable")
			end

			vim.keymap.set("n", "<leader>tc", function()
				require("copilot.suggestion").toggle_auto_trigger()
				local enabled = vim.b.copilot_suggestion_auto_trigger ~= false
				vim.notify("Copilot inline AI: " .. (enabled and "ON" or "OFF"), vim.log.levels.INFO)
			end, { desc = "Toggle Copilot inline AI" })
		end,
	},
}
