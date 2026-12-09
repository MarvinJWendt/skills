---
name: fix-upstream
description: "Fix a bug or gap in someone else's project and send it upstream as a pull request: fork, learn and follow the project's contribution conventions, develop and test inside Docker so the upstream code leaves no trace on the host, open a clean PR, then remove every local leftover. Use when the user wants to contribute a fix to a third-party library, CLI, framework, or tool, asks to send a patch or PR upstream, wants a bug they found fixed at the source rather than worked around, or asks to address review comments on such a PR."
metadata:
  requires: commit report-issue technical-writing
---

# Fix it upstream

The deliverable is a finished pull request a maintainer can merge without asking for changes, and a host that looks as if the work never happened. Two places hold everything:

- **The workspace:** a fresh temporary directory outside every other repository. It holds the clone. You edit and run git here, on the host, with the host's credentials.
- **The sandbox:** one Docker container that executes everything from upstream: dependency installs, builds, tests, linters, formatters, code generation. Toolchains, caches, and install scripts stay inside it, and no credential enters it.

Name both after a short **slug** for the fix (`fix-csv-newline`), and label every Docker object you create with `fix-upstream=<slug>`. The label is how the cleanup finds them.

Two entry points lead here. A new fix starts at step 1. A request to address review comments on an open PR follows [Addressing a review](#addressing-a-review).

## Running unattended

When the user is away and nobody can answer the stops below, take the safe default and list each one in the report:

- The project rejects AI-assisted contributions, or the fix is a security vulnerability: send nothing.
- Docker is missing, or the project cannot run in it: run nothing on the host and stop.
- Anything else that waits on the user (the issue, a CLA, the size question): finish the work through step 5, push the branch to the fork, and leave the PR unopened.

## 1. Learn how the project works

Read before you touch code. Each of these can change what the PR must look like, or whether to send one at all:

- `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `.github/PULL_REQUEST_TEMPLATE.md` (or the `PULL_REQUEST_TEMPLATE/` folder), `DEVELOPMENT.md`, `HACKING.md`, and the readme's contributing section, in the root, `.github/`, or `docs/`. The owner's `.github` repository supplies defaults when the repo has none.
- The CI workflows: they are the real definition of which tool versions, checks, and commands a PR must pass.
- The last 20 merged PRs and `git log` on the default branch: title and commit format, how big a PR usually is, whether tests and changelog entries come with fixes, how maintainers phrase review requests.

Extract the **house rules** and keep them as a checklist for step 6. Typical ones: the target branch, branch naming, a commit or PR title convention (Conventional Commits, a `pkg:` prefix), DCO sign-off, a CLA, a changeset or changelog entry, a policy on AI-assisted contributions, and the commands that must pass locally.

Then settle these before going further:

- **The issue.** Every PR links the issue it fixes. When none exists, hand off to `report-issue` and wait until the user has filed it. When `report-issue` handed off to you, its repro is the starting point for the test in step 4.
- **The size.** A fix that adds or changes public API, changes a default, or changes behavior users rely on needs the maintainers' agreement on the approach before code. Make sure the issue proposes the approach, then ask the user whether to continue now or wait for the maintainers' answer.
- **Already fixed.** An open PR or a recent commit covers it (`gh pr list --repo <owner>/<repo> --search "<symptom>" --state all`): give the user the link and stop.
- **Policy.** The project rejects AI-assisted contributions, or needs something only the user can give (a disclosure in their own words, a signed CLA): tell the user and stop.
- **Security.** The fix closes a vulnerability: `SECURITY.md` names the private channel, and a public PR is the wrong place. Tell the user and stop.

## 2. Fork and clone

- `gh repo fork <owner>/<repo> --clone=false`. When the user already has a fork, reuse it and bring it up to date with `gh repo sync <user>/<repo>`.
- Clone the upstream repository into the workspace, add the fork as a second remote, and branch from the latest upstream target branch, named the way the house rules say.

A plain clone executes nothing. From here on, any command that would run upstream code goes into the sandbox.

## 3. Build the sandbox

Pick the image the project itself develops in, in this order:

1. `.devcontainer/devcontainer.json`: its image, or its Dockerfile.
2. A development Dockerfile or compose file in the repo.
3. The official image of the language at the exact version CI uses (`.nvmrc`, `.tool-versions`, `go.mod`'s `toolchain`, `rust-toolchain.toml`, the setup step in the workflow).

Note the output of `docker image ls -q` first, so the cleanup knows which images you added. Then start one long-lived container with the workspace bind-mounted and run everything through `docker exec`:

```sh
docker run -d --name fix-upstream-<slug> --label fix-upstream=<slug> \
  --user "$(id -u):$(id -g)" -e HOME=/tmp/home \
  -v "<workspace>":/src -w /src <image> sleep infinity
docker exec fix-upstream-<slug> <command>
```

- `--user` with the host's ids keeps every file written into the bind mount owned by the user, so the workspace deletes cleanly later. Use `docker exec -u 0` only for system packages inside the container.
- Caches live in the container's own filesystem under `HOME` and disappear with it.
- Services the tests need (a database, a queue) come from the project's compose file, started with `-p fix-upstream-<slug>` so the cleanup can tear them down.
- When you build an image, pass `--label fix-upstream=<slug>`.

Upstream install scripts can register git hooks in the bind-mounted `.git` (husky, lefthook, pre-commit). Those would run upstream code on the host at your next commit, so commit with `git -c core.hooksPath=/dev/null` and run the checks the hooks stand for inside the sandbox.

When the project cannot run in Docker (a macOS or Windows API, a GUI, real hardware), stop and ask the user before running anything of it on the host.

The step is done when the project's own test command passes in the sandbox on the untouched branch. A failure there belongs to the environment or to upstream, and you need to know which before you change anything.

## 4. Fix it

Write the fix as a maintainer of this project would. The surrounding code is the style guide: naming, error handling, comment density, test layout. Keep the diff to what the fix needs. A drive-by cleanup, a reformatted file, or a bumped dependency turns a quick review into a slow one.

- Add a test that fails without the fix and passes with it, in the style of the tests next to it. Confirm both runs in the sandbox.
- Update the docs when behavior a user can see changes, and add the changelog entry or changeset when the house rules ask for one.
- Run every check CI runs, in the sandbox: formatter, linter, type checker, the full test suite for the package you touched.

The step is done when every check is green and `git diff` against the target branch contains nothing that is not the fix, its test, and the entries the house rules require.

## 5. Commit and push

- Write the commits with the `commit` skill. Where the house rules demand more, they win: a `Signed-off-by` via `git commit -s`, a scope, a ticket reference, one commit per PR.
- Push the branch to the fork: `git push -u <fork-remote> <branch>`.

## 6. Open the PR

Write the description with `technical-writing`, inside the project's PR template: keep its headings, fill every section, and tick only the checkboxes that are true. It answers what was broken, why, how the fix works, and how it was tested, and links the issue with the closing keyword the project uses (`Fixes #123`). When the fix changes anything visible, UI work above all, add before and after screenshots taken in the sandbox, uploaded and embedded as Markdown images. Redact it the way `report-issue` step 5 does, screenshots included: nothing in it identifies the user's machine, employer, or private code.

Walk the house-rules checklist from step 1 line by line, then open the PR against upstream, ready for review:

```sh
gh pr create --repo <owner>/<repo> --base <target> --head <user>:<branch> \
  --title "<title>" --body-file <file>
```

## 7. Leave a clean host

The fork and its branch stay, because the PR lives on them. Everything else goes:

- `docker rm -fv` every container and `docker compose -p fix-upstream-<slug> down -v` for the services. The `-v` takes the anonymous volumes along: images such as `postgres` or `docker:dind` declare a `VOLUME`, and those volumes carry no label, so the label filter below never finds them.
- `docker volume rm` and `docker image rm` everything labeled `fix-upstream=<slug>`, plus every image missing from the list you noted in step 3.
- Delete the workspace, including the body file, and the repro directory `report-issue` handed over.

The step is done when `docker ps -a`, `docker volume ls`, and `docker image ls`, each filtered by `label=fix-upstream=<slug>`, return nothing, the image list matches the one from step 3, and the workspace no longer exists.

## 8. Report

Give the user the PR link, the house rules you followed that were not obvious, the CI state of the PR (first-time contributors often wait for a maintainer to approve the run), and anything that waits on them: a CLA to sign, a disclosure to write, review comments to answer.

## Addressing a review

The PR is open and a maintainer asked for changes. Rebuild instead of keeping a workspace around between rounds:

1. Read the PR, every review thread, and the house rules again (`gh pr view <url> --comments`, `gh api repos/<owner>/<repo>/pulls/<n>/comments`).
2. Clone the fork's PR branch into a fresh workspace, add upstream as a remote, and build the sandbox as in step 3.
3. Sort each thread into a change you make or a disagreement. A disagreement (the request would break something, or contradicts another reviewer) goes to the user with your reasoning, and you wait for their call before answering it.
4. Make the changes as in step 4 and commit as in step 5. Add commits on top unless the house rules ask for a rewritten history, and push to the fork.
5. Reply to every thread you addressed, briefly, naming the commit that handles it. Leave resolving threads to the reviewer.
6. Clean up as in step 7 and report as in step 8.
