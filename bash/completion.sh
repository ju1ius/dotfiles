# vim: ft=sh
# shellcheck shell=bash

if [[ -f /usr/share/doc/fzf/examples/completion.bash ]]; then
  source /usr/share/doc/fzf/examples/completion.bash
fi

# https://github.com/cykerway/complete-alias
# this must com last to avoid conflicts, see: https://github.com/cykerway/complete-alias/issues/46
if [[ -f ~/.dotfiles/deps/complete-alias/complete_alias ]]; then
  export COMPAL_AUTO_UNMASK=1
  source ~/.dotfiles/deps/complete-alias/complete_alias
  complete -F _complete_alias "${!BASH_ALIASES[@]}"
fi
