#!/usr/bin/env bash
# Shared helpers for HEAPP lab scripts. Source this, do not execute it.

# Colours (disabled when not a TTY)
if [[ -t 1 ]]; then
  RED=$'\e[31m'; GRN=$'\e[32m'; YLW=$'\e[33m'; BLU=$'\e[34m'; DIM=$'\e[2m'; RST=$'\e[0m'
else
  RED=""; GRN=""; YLW=""; BLU=""; DIM=""; RST=""
fi

pass()  { printf "  ${GRN}\xe2\x9c\x93${RST} %s\n" "$1"; }
fail()  { printf "  ${RED}\xe2\x9c\x97${RST} %s\n" "$1"; FAILS=$((FAILS+1)); }
warn()  { printf "  ${YLW}!${RST} %s\n" "$1"; WARNS=$((WARNS+1)); }
info()  { printf "  ${DIM}%s${RST}\n" "$1"; }
head1() { printf "\n${BLU}== %s ==${RST}\n" "$1"; }

# Compare two dotted versions. returns 0 if $1 >= $2
ver_ge() { printf '%s\n%s\n' "$2" "$1" | sort -V -C; }
