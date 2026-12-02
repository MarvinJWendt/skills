---
name: push
description: Push this session's commits on the current branch to its remote, committing the session's uncommitted work first. Run it on the user's explicit request or /push, never because a task just finished.
metadata:
  requires: commit
---

The user asking for the push is the approval for this session's work. Ask again only where step 2 says so.

When this fires while a task is still in progress, the push queues behind it. Finish the task first, through whatever verification it calls for, then run the steps below. The push goes out with the finished work, never with a half-done tree.

A push carries this session's work and nothing else. Other sessions and the user share the tree, so their uncommitted files and their local commits are not yours to publish.

1. `git status --short`. If files this session changed are uncommitted, run the `commit` skill, which commits them by path. Every other uncommitted change stays where it is; a push never carries it.
2. `git log --oneline @{u}..HEAD` lists the outgoing commits; on a branch with no upstream yet, compare against `origin/HEAD` instead. When this session made commits and the list holds one it did not make, show the list and ask before pushing. When this session made none, the outgoing commits are what the user asked to push.
3. Push: `git push`, or `git push -u origin HEAD` when the branch has no upstream yet.
4. If a pre-push hook rejects the push, read its output, fix the actual cause, run the `commit` skill again, and push again. `--no-verify` stays off unless the user asks for it.

When the remote rejects the push because it has moved ahead, report that and stop. Reconciling the histories, and anything involving a force push, is the user's call.

Report the branch, its remote, and the subjects of the commits that went out.
