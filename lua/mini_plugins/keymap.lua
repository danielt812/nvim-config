local keymap = require("mini.keymap")

-- stylua: ignore start
local map_multistep = keymap.map_multistep
local map_combo     = keymap.map_combo
-- stylua: ignore end

local tab_steps = {
  "minisnippets_next",
  "increase_indent",
  "jump_after_tsnode",
  "jump_after_close",
  "minisnippets_expand",
}
map_multistep("i", "<tab>", tab_steps)

local shifttab_steps = {
  "minisnippets_prev",
  "decrease_indent",
  "jump_before_tsnode",
  "jump_before_open",
}

map_multistep("i", "<s-tab>", shifttab_steps)

-- stylua: ignore start
map_multistep({ "i", "c" }, "<c-j>",  { "pmenu_next" })
map_multistep({ "i", "c" }, "<c-k>",  { "pmenu_prev" })
map_multistep({ "i", "c" }, "<c-cr>", { "pmenu_accept" })
-- stylua: ignore end

-- Handle pair plugins
map_multistep("i", "<cr>", { "pmenu_accept", "nvimautopairs_cr", "minipairs_cr" })
map_multistep("i", "<bs>", { "nvimautopairs_bs", "minipairs_bs" })

-- Clear multicursors (cursors are per-buffer) then search highlight
-- Mode is checked before the key is processed, so <esc> leaving Insert/Visual keeps cursors
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
local function clear_esc()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  return "<cmd>nohlsearch<cr>" -- Returned as keys: :nohlsearch has no effect inside a function
end

map_combo("n", "<esc>", clear_esc, { desc = "Clear multicursors and highlight" })
