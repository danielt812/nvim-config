-- #############################################################################
-- #                                Multicursor                                #
-- #############################################################################

-- Built-in multicursor (Nvim 0.13+), see `:h multicursor`
-- Clearing cursors with <Esc> lives in mini_plugins/keymap.lua (mini.keymap combo)

local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

local function has_cursors() return #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 end

-- Match -----------------------------------------------------------------------

--- Add a cursor on the current match and jump to the next/previous one
--- @param forward boolean: Direction to step through matches.
local function match_add(forward)
  -- Search is only used to find matches; hide its highlight so just the cursors show
  local nohl = "<Cmd>nohlsearch<CR>"
  -- Force 'follow' off (built-in q=, keys are noremap): Visual Q leaves it on, which makes n drag new cursors along
  local no_follow = "2q="
  return function()
    -- First press: search word under cursor and move to its start
    if not has_cursors() then return no_follow .. (forward and "*N" or "#N") .. "1Qn" .. nohl end
    -- Later presses: step in requested direction regardless of last search direction
    local step = ((vim.v.searchforward == 1) == forward) and "n" or "N"
    return no_follow .. "1Q" .. step .. nohl
  end
end

-- stylua: ignore start
vim.keymap.set("n", "<C-n>", match_add(true),  { expr = true, desc = "Add cursor at next match" })
vim.keymap.set("n", "<C-p>", match_add(false), { expr = true, desc = "Add cursor at previous match" })
-- stylua: ignore end

-- Toggle ----------------------------------------------------------------------

-- q toggles a cursor like Q, which also disables macro recording
-- Counts pass through: 1q adds, 2q removes. In Visual, q places a cursor per line
-- Mapping q drops q= q: q/ q? (use :<C-f> and /<C-f> for the cmdline window)
vim.keymap.set({ "n", "x" }, "q", "Q", { desc = "Toggle multicursor" })

-- Q takes over q= (follow mode: motions move every cursor). Counts pass through: 1Q on, 2Q off
vim.keymap.set("n", "Q", "q=", { desc = "Toggle multicursor follow" })

-- Line ------------------------------------------------------------------------

--- Place a cursor, open an empty line below/above (like go/gO) and move onto it
--- @param below boolean: Open the line below (true) or above (false).
local function line_add(below)
  return function()
    -- Mappings replay at every cursor; only the primary should open lines
    if vim.v.cascading then return end
    for _ = 1, vim.v.count1 do
      vim.cmd("normal! 1Q")
      local row = vim.api.nvim_win_get_cursor(0)[1]
      local at = below and row or row - 1 -- 0-based insert index
      vim.api.nvim_buf_set_lines(0, at, at, false, { "" })
      vim.api.nvim_win_set_cursor(0, { at + 1, 0 })
    end
  end
end

-- stylua: ignore start
vim.keymap.set("n", "<Down>", line_add(true),  { desc = "Add cursor and open line below" })
vim.keymap.set("n", "<Up>",   line_add(false), { desc = "Add cursor and open line above" })
-- stylua: ignore end
