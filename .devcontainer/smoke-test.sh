#!/usr/bin/env bash
set -euo pipefail

check_tools_installed() {
  echo "==> Checking for missing tools"
  # mise exits zero even when tools are missing.
  local missing
  missing=$(mise ls --missing)
  if [ -n "$missing" ]; then
    echo "$missing" >&2
    return 1
  fi
}

check_ghc_runs() {
  echo "==> Running GHC"
  ghc --version
}

check_hooks_pass() {
  echo "==> Running the hooks on every file"
  prek run --all-files --show-diff-on-failure
}

# A checkout shared with the host can carry a hook that fails in the container.
install_hook() {
  local existing=$1
  if [ -e "$existing" ]; then
    cp "$existing" .git/hooks/pre-commit
  else
    prek install
  fi
}

# A temporary clone protects the caller's branch and index.
check_commit_succeeds() (
  echo "==> Committing with the hooks installed"
  hook=$(realpath "$(git rev-parse --git-path hooks/pre-commit)")
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT

  git clone --quiet . "$scratch"
  cd "$scratch"
  export MISE_TRUSTED_CONFIG_PATHS="$scratch"
  git switch --quiet --create smoke-test
  install_hook "$hook"

  echo "# Smoke test" > smoke-test.md
  git add smoke-test.md
  git -c user.name=smoke-test -c user.email=smoke-test@localhost \
    commit --no-gpg-sign --message "Smoke test"
)

cd "$(dirname "$0")/.."
check_tools_installed
check_ghc_runs
check_hooks_pass
check_commit_succeeds
echo "==> Smoke test passed"
