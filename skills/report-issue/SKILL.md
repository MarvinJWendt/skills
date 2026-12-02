---
name: report-issue
description: "Report a bug in an external dependency (a library, CLI, framework, or tool someone else maintains) to its issue tracker: reproduce it on the latest release, follow the project's issue template and contributing rules, redact private data, and hand the user a link that opens the issue pre-filled. Use when the user found a bug in a third-party project and wants to report it, asks to draft or file an upstream issue, or asks whether a bug is worth reporting."
metadata:
  requires: technical-writing fix-upstream
---

# Report an issue upstream

The user found a bug in someone else's project. The deliverable is a link that opens a new issue pre-filled with a report the maintainers can act on without a single follow-up question. The user opens it, reads it, and submits. Never submit the issue yourself: no `gh issue create`, no API call, no browser automation that clicks submit.

## 1. Learn how the project takes reports

Read before you write. Each of these can change where the report goes or what it must contain:

- `CONTRIBUTING.md`, `SECURITY.md`, `SUPPORT.md`, and the readme's section on bugs, in the repo root, `.github/`, or `docs/`.
- `.github/ISSUE_TEMPLATE/`: every template, plus `config.yml`. When the repo has no templates, check the owner's `.github` repository, which supplies org-wide defaults.
- On GitLab, `.gitlab/issue_templates/`.

`gh api repos/<owner>/<repo>/contents/<path>` reads these without a clone.

Act on what you find:

- **Security vulnerability:** stop. Point the user at the private channel `SECURITY.md` names, or the repo's private vulnerability reporting. A public issue is the wrong place.
- **The project asks for questions or ideas elsewhere** (`contact_links` in `config.yml`, a discussions board, a forum): when the problem is a usage question rather than a defect, say so and give that link instead.
- **A template fits:** use it. Fill every required field, keep its headings, and keep the checkboxes it asks you to tick, ticking only the ones that are true.
- **A rule from the contributing guide** (one bug per issue, a minimal repro repository, a title prefix, the output of a `doctor` or `info` command): follow it.

## 2. Check that it is not already known

Search open and closed issues for the error message and the symptom (`gh search issues --repo <owner>/<repo> "<error text>"`). Read the changelog and the commits since the user's version.

- Fixed in a newer release: tell the user which version fixes it and stop.
- An open issue covers it: give the user that link. Suggest a comment only when the user's case adds a new fact, such as another platform or a smaller repro.

## 3. Reproduce on the latest version

A report against an old version wastes the maintainers' time. Reproduce the bug on the latest release before you write anything.

- Build a minimal **repro**: a scratch project in a fresh temporary directory, outside the user's repository, that depends on nothing but the package under test and fails with as little code as possible. Strip everything the bug survives without.
- Run it in Docker whenever the bug can show there: an official image of the runtime, the repro bind-mounted, `docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp`, so the package, its toolchain and its caches never reach the host. Fall back to the host only when the bug depends on it (a macOS or Windows API, a GUI, a device), and then install into the scratch directory rather than globally.
- Pin the exact version you tested. When the default branch is cheap to test (a git dependency, a nightly build), test it too and say so in the report.
- Record what you ran and the exact output.

The step is done when the repro fails on the latest release with the same symptom the user saw. When it does not fail, the bug is fixed or depends on something in the user's setup. Report that to the user and stop before drafting.

## 4. Draft the issue

Load `technical-writing` and write the issue as a passage under it. A good report is short, and every line answers a question a maintainer would otherwise ask:

- **Title:** the symptom and its trigger, specific enough to tell apart from other issues ("`parse()` drops the last row when the input ends without a newline", not "Parser bug").
- **What happens and what you expected,** each in a sentence or two.
- **Steps to reproduce:** the repro inline when it fits in a screen of code, otherwise a link the user will publish. Commands in order, so a maintainer can paste them.
- **Actual output:** the error, the stack trace, or the wrong value, trimmed to the part that matters, in a code block.
- **Environment:** package version, runtime version, OS and architecture, and anything else the template asks for.
- **Cause, when you found it:** a link to the line at a commit SHA and one sentence on why it fails. Leave out guesses.
- **Screenshots, when the bug is visible:** a broken layout, a wrong render, a glitch in a UI or terminal that text cannot show. Take them from the repro, upload them, and embed them as Markdown images.

The tone is one engineer to another: plain, factual, and polite without ceremony.

## 5. Redact

The report goes public, and a stack trace from the user's machine carries their machine with it. Replace before the text leaves your hands:

| Kind | Replacement |
| --- | --- |
| Absolute paths, home directories, user names in paths | `/path/to/project/...`, `~/...` |
| Host names, internal domains and IP addresses, internal URLs | `example.com`, `my-host` |
| Emails, names of people, company and product names | a neutral placeholder |
| Tokens, keys, passwords, cookies, connection strings | `<redacted>` |
| Private package names, internal repositories, proprietary code | generic names, or code rewritten in the repro |

The step is done when you have scanned every line of the draft, code blocks and logs included, and looked at every screenshot, and nothing in it identifies the user, their employer, or their systems. When a fact matters to the bug and cannot be redacted, ask the user before you keep it.

## 6. Build the link

Percent-encode every value. Build the URL with a tool, never by hand: `jq -rn --arg v "$text" '$v|@uri'` or `node -e 'console.log(encodeURIComponent(process.argv[1]))' "$text"`.

| Tracker | URL |
| --- | --- |
| GitHub, Markdown template or none | `https://github.com/<owner>/<repo>/issues/new?template=<file>.md&title=<t>&body=<b>&labels=<l>` |
| GitHub, issue form (`.yml`) | `https://github.com/<owner>/<repo>/issues/new?template=<file>.yml&title=<t>&<field-id>=<value>&...` |
| GitLab | `https://gitlab.com/<group>/<project>/-/issues/new?issuable_template=<name>&issue[title]=<t>&issue[description]=<b>` |

An issue form ignores `body`: fill each field through its `id` from the template's YAML. A field without an `id` cannot be pre-filled; give the user its text to paste. Pass `labels` only when the template or contributing guide names them, since labels the user cannot set are dropped.

Keep the URL under about 8,000 characters, the length GitHub accepts. When the report is longer, link with the title and the short fields only, and give the user the remaining text to paste.

## 7. Hand it to the user

Show, in this order:

1. The drafted issue as it will appear, so the user can review it without opening the link.
2. The link.
3. What you verified: the version you reproduced on, and in which environment.
4. What you redacted, in one line, and anything you left for the user to fill.

Then ask the user whether to send a fix as well. When they want one, keep the repro and hand off to `fix-upstream` once they have submitted the issue: the repro becomes the starting point for its test, and its cleanup removes the repro too.

Otherwise leave nothing behind: delete the scratch directory, the containers, and any image you pulled only for the repro (compare against `docker image ls` from before you started). The repro survives inside the report. The one exception is a repro too large to inline: keep it until the user has published it, and tell them the path and the command that removes it.
