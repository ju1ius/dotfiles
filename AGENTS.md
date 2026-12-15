# AGENTS.md

## Context
This directory is a dotfiles repository. It uses mise (`mise.toml`, applied by `./install`) to install files and directories from the repo into the user home directory, plus apt packages and repos (`[bootstrap]`). Global tools are in `mise/config.toml`.

## Scope & Constraints
- **Workspace:** Only edit files inside this directory. Do not touch unrelated dotfiles or `~/.config` / `~/.local` paths directly. 
- **Minimal diff & preservation:** Preserve the existing code style, formatting, naming conventions, and file/directory structure. Do not rename, move, split, or merge files, and do not perform unsolicited refactoring or reformatting beyond what the task requires.
- **Git hygiene:** Do not run `git commit`, `git push`, or destructive git commands. Leave changes unstaged/staged for manual `git diff` review.