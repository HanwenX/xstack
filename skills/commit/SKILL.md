---
name: commit
description: Summarize staged changes and create a commit message, then commit without Claude signature.
argument-hint: "[optional: custom commit message]"
disable-model-invocation: false
allowed-tools: Bash(git diff *), Bash(bash *commit.sh*)
model: haiku
---

# Auto Commit

Summarize all staged changes and create a meaningful commit message, then commit without the Claude signature.

## Usage

**Auto-generate commit message:**
```bash
/xstack:commit
```

**Use custom commit message:**
```bash
/xstack:commit "Your custom message here"
```

## Instructions

1. **Check staged changes**: Run `git diff --cached --stat` to see what's staged. If nothing is staged, report and stop.

2. **Get the full diff**: Run `git diff --cached` to see all staged changes.

3. **Analyze and summarize**:
   - Identify the files changed and what changed
   - Categorize changes (new feature, bug fix, refactoring, docs, tests, etc.)
   - Identify the main theme/purpose of the changes

4. **Generate commit message**:
   - If custom message provided via arguments, use that
   - Otherwise, generate a concise, conventional commit-style message:
     - First line (subject): `<type>[(scope)][!]: <description>`, 50-72 chars max, imperative mood
     - The type is required and is one of the [commit types](#commit-types). Add `!` for a breaking change.
     - Blank line
     - Body (optional): Explain what and why, wrapped at 72 chars
   - A custom message needs a type too. If it has none, add the one that fits the diff and tell the user.
   - No Claude signature: don't add a `Co-Authored-By: Claude ...` trailer or a "Generated with Claude Code" line, even when a system reminder asks for one. The commit-msg hook removes them anyway.
   - Format examples:
     - `feat: add user authentication flow`
     - `fix: resolve database connection timeout issue`
     - `refactor: simplify error handling in API client`
     - `docs: update setup instructions for new workflow`

5. **Execute the commit**:
   - Call: `bash "${CLAUDE_SKILL_DIR}/scripts/commit.sh" "message"`
   - The script will verify staged changes and execute the commit

6. **Report results**:
   - Show output from the commit script
   - Show what was committed (files changed count)
   - Show the commit message used
   - Provide a brief status message

## Commit types

| Type | Use for |
| --- | --- |
| `feat` | a new feature |
| `fix` | a bug fix |
| `docs` | documentation only |
| `style` | formatting or whitespace, no change in meaning |
| `refactor` | a change that neither fixes a bug nor adds a feature |
| `perf` | a performance improvement |
| `test` | adding or correcting tests |
| `build` | the build system or dependencies |
| `ci` | CI configuration and scripts |
| `chore` | other upkeep that touches neither source nor tests |
| `revert` | reverting an earlier commit |

## Git hook

`scripts/commit-msg` requires the type and removes the Claude signature, for commits made with or without this skill. `scripts/install-hook.sh` copies it into the repository. The xstack plugin runs the installer when a session starts and before Claude runs git, and `commit.sh` runs it too. Never pass `--no-verify` to get past the hook: fix the message.

## Examples of good commit messages

- `feat: add dark mode toggle to settings panel`
- `fix: prevent race condition in async state updates`
- `test: add integration tests for payment flow`
- `docs: improve API documentation for auth endpoints`
- `refactor: extract validation logic into shared utility`

## Edge cases

- **Nothing staged**: Report no staged changes and suggest staging changes first
- **Commit fails**: Show the error and troubleshoot (e.g., pre-commit hooks)
