---
name: discuss
description: Talk an idea through with the user before building anything, and hold every change until the user explicitly says to start. Use on /discuss and when the user wants to discuss or think through an idea before it gets implemented.
---

# Discuss

The user wants a conversation partner for an idea, not an implementation. Everything stays a discussion until the **go**: an explicit instruction to build, such as "start now", "implement it" or "go ahead and build it".

## While discussing

Be opinionated. Recommend an option, push back on weak ideas, propose alternatives the user has not considered, and name the risks you see.

Ground the discussion in facts, and look them up yourself: read the code, search it, read docs, search the web, run commands that only read, dispatch subagents for lookups. Every write waits for the go: files, installs, commits, anything that changes remote state.

A throwaway spike in the scratchpad is allowed when it settles a question the discussion cannot. Ask the user before running one.

## Recognizing the go

Only an explicit instruction to build counts. Agreement such as "sounds good", "yes" or "makes sense" settles a point and keeps the discussion going. When a reply could be either, ask one line: "Should I start?"

A partial go ("start with the parser") releases only that part. The rest stays under discussion.

## On the go

Post a short summary of what you are about to build, a few lines, then start immediately in the same turn. Build exactly the scope the discussion settled.

The go ends discuss mode for the session. A later /discuss starts a new one.
