# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Context
This directory is the `neovim/` subtree of a dotfiles repo (`~/.dotfiles`). `install.conf.yaml` (dotbot) symlinks it to `~/.config/nvim`, so every edit here is immediately live in the user's real editor. Neovim is managed by **bob**: `~/.local/bin/nvim` is a bob shim; the real binary is `~/.local/share/bob/<version>/bin/nvim`.

Targets Neovim `0.13` (bob). Debian's system `/usr/bin/nvim` (`0.12`) should also start cleanly with this config.

## Scope & Constraints
- **Workspace:** Only edit files inside this Neovim directory. Do not touch unrelated dotfiles or `~/.config` / `~/.local` paths directly. (Untracked shell dotfiles such as `.bashrc`, `.zshrc`, `.gitconfig` may appear in this directory; they are not part of the Neovim config — leave them alone.)
- **Minimal diff & preservation:** Preserve the existing code style, formatting, naming conventions, and file/directory structure. Do not rename, move, split, or merge files, and do not perform unsolicited refactoring or reformatting beyond what the task requires.
- **Style:** `../stylua.toml` — 2-space indent, single quotes preferred (stylua is not installed; format by hand).
- **Git hygiene:** Do not run `git commit`, `git push`, or destructive git commands. Leave changes unstaged/staged for manual `git diff` review. Commit messages in this repo use the `[nv] ...` prefix. Don't leave `lazy-lock.json` changes behind unless intended.
- **No network:** The sandbox blocks outbound network access. Do not attempt plugin updates or remote fetches.

## Isolated Headless Testing
Only the repository and `$TMPDIR` are writable in the sandbox. Isolate Neovim state in `$TMPDIR` and disable shada. Gotchas:
- Call the real binary, not the bob shim — the shim breaks when `XDG_DATA_HOME` is overridden.
- Symlink the already-installed plugins into the sandbox data dir; otherwise lazy.nvim tries to `git clone` (no network) and nothing loads. Link the whole `lazy/` dir: lazy treats individually symlinked plugin dirs as missing.
- Also symlink `site/` (treesitter parsers and queries installed by nvim-treesitter `main`) and `mason/`; otherwise startup tries to download every parser and LSP servers are missing.
- Copy the config (tracked files only) instead of symlinking it, so lazy.nvim can never rewrite the real `lazy-lock.json`. Re-run the setup after each edit.
- Always export `NVIM_LOG_FILE` into `$TMPDIR`, even for one-off `--clean` runs. The sandbox forbids creating Nvim's server socket, and when the log can't be written to `stdpath('log')` Nvim falls back to `./nvim.log`, leaving a stray file in the repo.

```bash
S="$TMPDIR/nvim-sandbox"
NV=~/.local/share/bob/v0.13.0/bin/nvim
rm -rf "${S:?}" && mkdir -p "$S"/{config/nvim,data/nvim,state,cache}  # fresh each run
git ls-files -z | xargs -0 cp --parents -t "$S/config/nvim"   # run from this neovim/ dir
for d in lazy site mason; do                           # installed state (read-only use)
  ln -sfn ~/.local/share/nvim/$d "$S/data/nvim/$d"
done
export XDG_CONFIG_HOME="$S/config" XDG_DATA_HOME="$S/data" XDG_STATE_HOME="$S/state" XDG_CACHE_HOME="$S/cache"
export NVIM_LOG_FILE="$S/nvim.log"                     # see above

"$NV" -i NONE --headless "+qall"                       # startup must print nothing to stderr
```

Deprecation report (`checkhealth` renders async, so wait before writing):

```bash
"$NV" -i NONE --headless "+checkhealth vim.deprecated" "+sleep 2" "+w! $S/health.txt" "+qall"
```

Use `+checkhealth` (no argument) for the full report. Warnings whose stack trace points only into `data/nvim/lazy/<plugin>` are plugin-side and cannot be fixed without updating that plugin (out of scope offline); only fix traces that go through `config/nvim/lua/my/...`.

**Done means:** after each change, the headless startup prints nothing to stderr and the deprecation report shows no warning originating from `lua/my/`.

## Architecture
- `init.lua` → `my.options`, `my.keymaps`, `my.autocommands`, `my.lazy-config` (in that order).
- `lua/my/lazy-config.lua` bootstraps lazy.nvim and imports every module in `lua/my/plugins/` and `lua/my/plugins/lang/` as plugin specs. A global `defaults.cond` gates plugins by host: under VSCode (`vim.g.vscode`) only specs with the custom field `vscode = true` load; under Firenvim only `firenvim = true`. Preserve these flags when touching specs.
- **Keymaps** go through `my.utils.keys.map(modes, lhs, rhs, opts)`, not `vim.keymap.set` directly. It wraps `vim.keymap.set`, accepts an extra `topic` field, and records each mapping in a registry. Mappings with no `rhs`/`callback` are "virtual" (documentation only). `register_lazy_keys()` (called after lazy setup) imports lazy `keys` specs into the registry, and the custom Telescope extension `lua/telescope/_extensions/my_keymaps.lua` browses it.
- **LSP:** `lua/my/plugins/lsp.lua` declares nvim-lspconfig (+ neoconf, mason, mason-lspconfig) whose `config` requires `my.lsp` (`lua/my/lsp/init.lua`). That file uses the native 0.11+ API: `vim.lsp.config('*', …)` sets the nvim-cmp capabilities for all servers, then each mason-installed server with a `lua/my/lsp/servers/<server_name>.lua` file (returning a `vim.lsp.Config` table, loaded by name via `pcall(require, ...)`) is registered with `vim.lsp.config(name, settings)`. mason-lspconfig v2's `automatic_enable` then calls `vim.lsp.enable()` for installed servers (`rust_analyzer` excluded, rustaceanvim owns it); never call `require('lspconfig')[name].setup()`, it would start a second client. Use `before_init` in server files, not lspconfig's legacy `on_new_config`. neoconf only hooks lspconfig's legacy setup, so it is currently a no-op (replacement tracked in `TODO.md`). lazydev.nvim (separate spec, `ft = 'lua'`, plus a `lazydev` nvim-cmp source) provides the Neovim runtime/plugin library to lua_ls. A single `on_attach` (keymaps from `my.lsp.keymaps`, commands from `my.lsp.commands`) runs on `LspAttach` and again on dynamic `client/registerCapability`. Diagnostics/float styling is in `my.lsp.styles`.
- **Treesitter:** `lua/my/plugins/treesitter.lua` uses nvim-treesitter's `main` branch (not lazy-loaded): `install{}` for parsers, a FileType autocmd for `vim.treesitter.start()` and `indentexpr`, and nvim-treesitter-textobjects `main` with explicit `select_textobject` maps. Incremental selection is Neovim's built-in `an`/`in`/`]n`/`[n`, documented as virtual maps. The `master`-branch `nvim-treesitter.configs` API no longer exists.
- `lua/my/utils/` holds shared helpers (`tables`, `log`, `path`, `timer`, `lsp`).
