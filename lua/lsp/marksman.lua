return {
  cmd = { "marksman", "server" },
  filetypes = { "markdown" },
  root_dir = function(bufnr, cb)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(fname, { ".marksman.toml", ".git" })
    if root then cb(root) end
  end,
  single_file_support = true,
  -- marksman (2026-02-08) advertises fileOperations filters with glob "**/*.{}"
  -- (empty extension list), which vim.glob.to_lpeg rejects and crashes
  -- mini.files create/delete. Replace it with the default markdown extensions.
  on_init = function(client)
    local file_ops = vim.tbl_get(client.server_capabilities, "workspace", "fileOperations") or {}
    for _, op in pairs(file_ops) do
      for _, filter in ipairs(op.filters or {}) do
        if filter.pattern and filter.pattern.glob == "**/*.{}" then filter.pattern.glob = "**/*.{md,markdown}" end
      end
    end
  end,
}
