# xstack

A collection of agent skills.

## Skills

- [`commit`](skills/commit/SKILL.md): summarizes staged changes, writes the commit message and commits without a Claude signature. A [git hook](#commit-hook) enforces its rules.

## Commit hook

Installing the plugin turns on a `commit-msg` git hook in the repositories you use Claude Code in, whether or not you use the `commit` skill. It covers your own commits as well as Claude's:

- The subject line must read `<type>[(scope)][!]: <description>`, where the type is `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` or `revert`. Merge, revert and autosquash messages that git writes are let through.
- Claude's `Co-Authored-By` trailer and "Generated with Claude Code" line are removed.

Git doesn't share hooks through a clone, so the plugin copies the hook into `.git/hooks/` when a session starts, and again before Claude runs git. A repository that has its own `commit-msg` hook or sets `core.hooksPath` is left alone.

- Turn it off in one repository: `git config xstack.hooks false`.
- Uninstalling the plugin leaves the copied hooks in place. Delete `.git/hooks/commit-msg` to remove one.
- It is a local check: `git commit --no-verify` skips it, and merges made on GitHub never run it.

## Layout

- `skills/<name>/SKILL.md`: one self-contained folder per skill.
- `hooks/`: the plugin's Claude Code hooks.
- `.claude-plugin/`: the plugin and marketplace manifests.

## Install

```
/plugin marketplace add HanwenX/xstack
/plugin install xstack@xstack
```

## Contributing

`main` is the official release branch and is protected. Changes go through a pull request and are squash-merged.
