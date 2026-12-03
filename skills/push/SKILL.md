---
name: push
description: Push the current branch to its remote with this session's work committed first, or in a fresh session everything not yet pushed. Run it on the user's explicit request or /push, never because a task just finished.
metadata:
  requires: commit
---

The user asking for the push is the approval for this session's work. Ask again only where step 2 says so.

When this fires while a task is still in progress, the push queues behind it. Finish the task first, through whatever verification it calls for, then run the steps below. The push goes out with the finished work, never with a half-done tree.

What the push carries depends on whether this session did any work:

- **Warm**, this session changed files or made commits: the push carries this session's work and nothing else. Other sessions and the user share the tree, so their uncommitted files and their local commits are not yours to publish.
- **Cold start**, this session has done nothing yet: the request means everything that is not pushed. That covers every uncommitted change in the tree and every outgoing commit, whoever made them.

1. `git status --short`. Warm: if files this session changed are uncommitted, run the `commit` skill, which commits them by path, and leave every other uncommitted change where it is. Cold start: if the tree is dirty, stage everything with `git add -A` and run the `commit` skill on the staged set, with every path in it counted as named by the user.
2. `git log --oneline @{u}..HEAD` lists the outgoing commits; on a branch with no upstream yet, compare against `origin/HEAD` instead. Warm: when the list holds a commit this session did not make, show the list and ask before pushing. Cold start: the whole list goes out.
3. Push: `git push`, or `git push -u origin HEAD` when the branch has no upstream yet.
4. If a pre-push hook rejects the push, read its output, fix the actual cause, run the `commit` skill again, and push again. `--no-verify` stays off unless the user asks for it.

When the remote rejects the push because it has moved ahead, report that and stop. Reconciling the histories, and anything involving a force push, is the user's call.

Report the branch, its remote, and the subjects of the commits that went out.
