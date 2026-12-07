---
name: fast
description: "Run a task in the least wall-clock time: parallel tool calls, up to three subagents, long commands in the background, and, when the task includes a push, the push before the slow verification so CI runs meanwhile. Use on /fast and when another skill hands off work to run fast, never because a task merely mentions speed."
metadata:
  requires: push full finish
---

# Fast

The user wants the task done in less wall-clock time. Speed comes from parallelism and from never idling on a wait. The quality bar stays where it is: every check the task would get anyway still runs, less of it runs in sequence.

## Parallel

- Send independent tool calls together in one turn: reads, searches, lookups, edits to separate files.
- Delegate independent chunks to subagents: a lookup across many files, a separate part of the change. Keep at most three running at once, unless the user sets another limit. Work that takes a handful of tool calls stays inline.
- Research as deep as the decision weighs, and stop once the answer is clear.

## Background

Run every command expected to take longer than about 30 seconds (builds, test suites, installs, image builds, deploys) through your harness's background execution, and continue with work that does not depend on it. Read its result when the harness signals completion; a step that needs the result waits for it. Without background support, run it in the foreground. Waiting goes through the harness's completion signal or a blocking watch command run in the background, never a sleep or poll loop.

## Push early, verify while CI runs

This section applies when the task includes a push, asked for by the user or by another skill such as `full`. Without one, finish the verification locally and leave the push to the user.

1. Run the quick local checks: build, typecheck, lint, and the tests the change touches. The full suite is CI's job.
2. When they pass, run the `push` skill, so CI and deploys start.
3. While CI runs, do the slow verification: run the app, exercise the change end to end the way a user would hit it, take screenshots. Everything that takes longer than the unit tests belongs here.
4. Watch the CI checks on the pushed commit in the background, including deploy checks that report on the commit.
5. Fix what verification or CI finds, commit the fix as a new commit, push again, and repeat step 3 for the part the fix touches.

Done means CI is green on the latest pushed commit and verification has no open findings. Rerun a failure that looks flaky once. Stop and report when the same failure survives three fix attempts, or when its cause sits outside the repo (infrastructure, secrets, quotas).

## With other skills

`fast` decides how the work runs. Skills like `full` and `finish` set the bar and the decision rules; where they conflict with this one, theirs wins.

## Report

Narrate progress in short lines as you go: what started, what finished, what failed. Close with what changed, the commits pushed, the final CI state with a link, and the verification findings fixed or left open.
