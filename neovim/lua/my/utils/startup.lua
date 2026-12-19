local M = {}

--- Opens NvimTree depending on the startup arguments.
--- Meant to be called from a `VimEnter` autocommand.
---
--- - `nvim`: opens NvimTree rooted at the CWD, keeping focus in the main window.
--- - `nvim <dir>`: opens NvimTree rooted at `<dir>`.
--- - `nvim <file>...`: does nothing.
---
--- Does nothing when NvimTree can't be loaded (i.e. VSCode, Firenvim).
---@param args vim.api.keyset.create_autocmd.callback_args The `VimEnter` event arguments
function M.open_file_explorer_for_startup_args(args)
  local has_tree, api = pcall(require, 'nvim-tree.api')
  if not has_tree then
    return
  end

  if vim.fn.argc() == 0 then
    -- argc() is 0 but a buffer is already loaded for `-q`, `-t`, `-S`, `-c 'e file'`
    if args.file == '' then
      api.tree.open()
      vim.cmd.wincmd('p')
    end
    return
  end
  local stat = vim.uv.fs_stat(args.file)
  if stat and stat.type == 'directory' then
    api.tree.open({ path = args.file })
  end
end

return M
