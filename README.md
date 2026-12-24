# xstack

A collection of agent skills.

## Skills

- [`commit`](skills/commit/SKILL.md): summarizes staged changes, writes the commit message and commits without a Claude signature.

## Layout

- `skills/<name>/SKILL.md`: one self-contained folder per skill.
- `.claude-plugin/`: the plugin and marketplace manifests.

## Install

```
/plugin marketplace add HanwenX/xstack
/plugin install xstack@xstack
```

## Contributing

`main` is the official release branch and is protected. Changes go through a pull request and are squash-merged.
