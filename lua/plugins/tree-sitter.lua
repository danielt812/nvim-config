local treesitter = require("nvim-treesitter")

-- Add here more languages with which you want to use tree-sitter
-- To see available languages:
--   Execute `:lua require('nvim-treesitter').get_available()`
--   Or visit 'SUPPORTED_LANGUAGES.md' file at
--   https://github.com/nvim-treesitter/nvim-treesitter/blob/main/SUPPORTED_LANGUAGES.md
local languages = {
  "angular",
  "bash",
  "c",
  "comment",
  "css",
  "diff",
  "dockerfile",
  "git_config",
  "git_rebase",
  "gitcommit",
  "gitignore",
  "go",
  "html",
  "http",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "make",
  "markdown",
  "python",
  "query",
  "regex",
  "scss",
  "sql",
  -- "tmux", -- https://github.com/nvim-treesitter/nvim-treesitter/commit/78bebef150057eff7f26044bb177fbbf82ff047d
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
  "zsh",
}

local isnt_installed = function(lang) return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 end

local to_install = vim.tbl_filter(isnt_installed, languages)

if #to_install > 0 then treesitter.install(to_install) end

-- Enable tree-sitter after opening a file for a target language.
-- Resolve filetype -> language inside the callback rather than precomputing a
-- filetype list here: nvim-treesitter registers mappings like
-- tsx -> typescriptreact in its plugin/ files, which haven't run yet at this
-- point, so a precomputed list would miss typescriptreact, sh, gitconfig, etc.
local function start_treesitter(args)
  local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)

  if lang and vim.list_contains(languages, lang) then
    vim.treesitter.start(args.buf, lang)
    vim.bo[args.buf].syntax = "OFF"
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
  desc = "Auto start treesitter",
  callback = start_treesitter,
})
