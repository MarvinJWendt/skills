---
name: handoff
description: Write a handoff document that summarises the current conversation, so a fresh agent can continue the work. Use when the user asks for a handoff.
---

Write a handoff document summarising the current conversation so a fresh agent can continue the work.

## Location

Pick a slug: two or three kebab-case words naming the topic (`sbx-proxy-rotation`).

- By default, write to `/tmp/handoff/<slug>/HANDOFF.md`.
- When the user asks for the handoff in the current directory, write to `<cwd>/.handoff/<slug>/HANDOFF.md`.

## Content

Include a "suggested skills" section, naming which skills the next agent should call the Skill tool for.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.

End the document with a "cleanup" section telling the next agent to delete the handoff directory, by its absolute path, once the work is done, without asking for confirmation. For a handoff in the current directory, it also deletes `.handoff` when that leaves it empty.

## Report

Finish by printing the absolute path of `HANDOFF.md`, alone on its own line.
