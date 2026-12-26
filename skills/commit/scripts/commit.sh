#!/bin/bash
# Auto-commit script with staged change analysis
# This script is called after Claude generates the commit message

set -e

# Get the commit message from argument or stdin
COMMIT_MSG="${1:-}"

if [ -z "$COMMIT_MSG" ]; then
    echo "Error: No commit message provided"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Verify there are staged changes
if git diff --cached --quiet; then
    echo "Error: No staged changes to commit"
    exit 1
fi

# Install the git hook, so that commits made without this skill follow the same rules.
bash "$SCRIPT_DIR/install-hook.sh"

# Run the hook's checks here as well: it is not installed where the repository has its own hooks.
MSG_FILE="$(mktemp)"
trap 'rm -f "$MSG_FILE"' EXIT
printf '%s\n' "$COMMIT_MSG" > "$MSG_FILE"
XSTACK_ENFORCE=1 bash "$SCRIPT_DIR/commit-msg" "$MSG_FILE"

git commit -F "$MSG_FILE"

# Show result
COMMIT_HASH=$(git rev-parse --short HEAD)
echo ""
echo "Commit successful: $COMMIT_HASH"
