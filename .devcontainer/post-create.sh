#!/usr/bin/env bash
set -euo pipefail

# Docker creates the Claude config volume root-owned because the image has no
# ~/.claude to copy ownership from.
sudo chown "$(id -u):$(id -g)" "$CLAUDE_CONFIG_DIR"

mise install

# Renovate bumps GHC in tested-with and cabal in ci.yml, so read both there.
first_match() {
  local version
  version=$(sed -n "$1" "$2" | head -n 1)
  echo "${version:?no version found in $2}"
}
# set -e ignores a failed substitution inside a command's arguments.
ghc=$(first_match 's/^ *GHC *== *\([0-9.]*\).*$/\1/p' network-arbitrary.cabal)
cabal=$(first_match 's/^ *CABAL_VERSION: "\(.*\)"$/\1/p' .github/workflows/ci.yml)

# ghcup doesn't retry failed downloads. Its docs omit GHCUP_CURL_OPTS, which
# passes options to curl.
ghcup_install() {
  GHCUP_CURL_OPTS="--retry 5" ghcup install "$1" "$2" --set
}
ghcup_install ghc "$ghc"
ghcup_install cabal "$cabal"
cabal update
