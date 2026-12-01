# Skills

Agent skills that I write and use myself.

I write each skill from a problem that I had in my daily work. Each skill follows the [Agent Skills specification](https://agentskills.io/specification), so it works in Claude Code and in other agents that support skills.

## Install

```bash
npx skills@latest add rizaadi/skills
```

Or, in Claude Code, install it as a plugin:

```
/plugin install riza --marketplace rizaadi/skills
```

On Claude Code before 2.1.275, use two steps:

```
/plugin marketplace add rizaadi/skills
/plugin install riza@rizaadi
```

Plugin skills have a namespace, so you call them as `/riza:adb-wifi`. Claude also uses them without a command when your request matches.

## Why use it?

Agents are good at general work, but they do not know the small traps in real tools and workflows. They trust a result that is wrong, retry a step that cannot work, or tell you that a task is done when it is not.

I find these traps in my own work. Each skill keeps the fix: the checks that catch the trap, and short instructions that tell the agent what to do next. The agent does not guess, and you do not lose time.

## Reference

- **[adb-wifi](skills/adb-wifi/SKILL.md)**: Connects a USB-attached Android device to adb over Wi-Fi, so you can unplug the cable during on-device tests. Requires adb and bash on macOS or Linux.

## License

[MIT](LICENSE)
