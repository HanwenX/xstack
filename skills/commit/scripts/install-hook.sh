#!/bin/bash
# Installs the commit-msg hook into the repository of the current directory. It never replaces a
# hook it did not write. Safe to run repeatedly.
#
# Usage: install-hook.sh [--session-start | --quiet]
#   --session-start  report as Claude Code hook JSON, so that the user sees the message
#   --quiet          report only an installation, as Claude Code hook JSON

set -euo pipefail

MODE="${1:-}"
SOURCE="$(cd "$(dirname "$0")" && pwd)/commit-msg"

# The messages are fixed text, so they need no JSON escaping.
report() {
    case "$MODE" in
        --session-start | --quiet) printf '{"systemMessage": "%s"}\n' "$1" ;;
        *) echo "$1" ;;
    esac
}

skip() {
    [ "$MODE" = "--quiet" ] || report "$1"
    exit 0
}

[ "$(git rev-parse --is-inside-work-tree 2>/dev/null || true)" = "true" ] || exit 0
[ "$(git config --type=bool --get xstack.hooks || true)" != "false" ] || exit 0

# core.hooksPath belongs to a hook manager such as husky, or is shared by every repository.
if [ -n "$(git config --get core.hooksPath || true)" ]; then
    skip "xstack: core.hooksPath is set, so the commit-msg hook was not installed and git does not enforce the xstack commit rules here."
fi

HOOKS_DIR="$(git rev-parse --git-path hooks)"
TARGET="$HOOKS_DIR/commit-msg"

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    if ! grep -q '^# xstack-commit-msg$' "$TARGET" 2>/dev/null; then
        skip "xstack: this repository has its own commit-msg hook, which was left alone. Git does not enforce the xstack commit rules here."
    fi
    if cmp -s "$SOURCE" "$TARGET" && [ -x "$TARGET" ]; then
        exit 0
    fi
fi

mkdir -p "$HOOKS_DIR"
TMP="$(mktemp "$HOOKS_DIR/commit-msg.XXXXXX")"
cp "$SOURCE" "$TMP"
chmod 755 "$TMP"
mv -f "$TMP" "$TARGET"

report "xstack: installed a commit-msg git hook that requires a type prefix and removes the Claude signature. Turn it off here with: git config xstack.hooks false"
