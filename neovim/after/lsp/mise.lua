-- Merged over nvim-lspconfig's `lsp/mise.lua`.
---@type vim.lsp.Config
return {
  -- If another TOML server (taplo, tombi…) attaches to the same buffers,
  -- hover, completion and formatting show up twice.
  -- Uncomment to keep only what mise adds (diagnostics, tasks, tools…).
  -- init_options = { formatting = false, hover = false, completion = false },
}
