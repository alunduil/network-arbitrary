#!/usr/bin/env bash
set -euo pipefail

check_tools_installed() {
  echo "==> Every tool in mise.toml is installed"
  # mise lists missing tools but still exits zero.
  local missing
  missing=$(mise ls --missing)
  if [ -n "$missing" ]; then
    echo "$missing" >&2
    return 1
  fi
}

check_ghc_runs() {
  echo "==> GHC runs"
  ghc --version
}

check_hooks_pass() {
  echo "==> The hooks pass on every file"
  prek run --all-files --show-diff-on-failure
}

# A checkout shared with the host can carry a hook that the container can't
# run, so test that hook when there is one.
install_hook() {
  local existing=$1
  if [ -e "$existing" ]; then
    cp "$existing" .git/hooks/pre-commit
  else
    prek install
  fi
}

# Commits in a throwaway clone, so the caller's branch and index stay
# untouched. The subshell body confines the cd, export, and trap.
check_commit_succeeds() (
  echo "==> A commit succeeds with the hooks installed"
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
