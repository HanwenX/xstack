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

# Commits made with this skill carry no Claude signature. Claude Code asks every session to end
# commit messages with a Co-Authored-By trailer, and the model can follow that over the skill, so
# drop Claude's trailers and "Generated with Claude Code" lines here, then any trailing blank lines.
COMMIT_MSG="$(printf '%s\n' "$COMMIT_MSG" \
    | grep -v -i -E '^[[:space:]]*(Co-Authored-By:.*(Claude|anthropic\.com)|(🤖[[:space:]]*)?Generated with \[?Claude Code\]?(\(|[[:space:]]*$))' \
    | sed -e :a -e '/^[[:space:]]*$/{$d;N;ba' -e '}' || true)"

if [ -z "$COMMIT_MSG" ]; then
    echo "Error: The commit message is empty once the Claude signature is removed"
    exit 1
fi

# Verify there are staged changes
if ! git diff --cached --quiet; then
    # Execute the commit without signature
    git commit -m "$COMMIT_MSG"

    # Show result
    COMMIT_HASH=$(git rev-parse --short HEAD)
    echo ""
    echo "Commit successful: $COMMIT_HASH"
else
    echo "Error: No staged changes to commit"
    exit 1
fi
