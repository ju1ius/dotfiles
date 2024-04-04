#!/bin/sh

if command -v batcat >/dev/null; then
  # https://github.com/sharkdp/bat/issues/1145
  exec col -bx | batcat -pl man
else
  exec col -bx | vim \
    -c "set ft=man nomod titlestring=${MAN_PN}" \
    -
fi
