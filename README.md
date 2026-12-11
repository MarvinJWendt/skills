<div align="center">

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
  <img src="assets/banner-light.svg" alt="skills: the agent skills I actually use, every day" width="100%">
</picture>
</p>

<br>

<p>
<a href="#install"><picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/btn-install-dark.svg">
  <img src="assets/btn-install-light.svg" alt="Install" height="40">
</picture></a>&nbsp;
<a href="#skills"><picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/btn-skills-dark.svg">
  <img src="assets/btn-skills-light.svg" alt="Browse skills" height="40">
</picture></a>&nbsp;
<a href="https://agentskills.io"><picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/btn-spec-dark.svg">
  <img src="assets/btn-spec-light.svg" alt="Agent Skills spec" height="40">
</picture></a>
</p>

<p><sub>WORKS WITH</sub></p>

<img alt="Claude Code" src="https://img.shields.io/badge/Claude%20Code-161b22?style=for-the-badge&logo=claude&logoColor=e8a87c"> <img alt="Codex" src="https://img.shields.io/badge/Codex-161b22?style=for-the-badge"> <img alt="Cursor" src="https://img.shields.io/badge/Cursor-161b22?style=for-the-badge&logo=cursor&logoColor=e8a87c"> <img alt="Gemini CLI" src="https://img.shields.io/badge/Gemini%20CLI-161b22?style=for-the-badge&logo=googlegemini&logoColor=e8a87c"> <img alt="OpenCode" src="https://img.shields.io/badge/OpenCode-161b22?style=for-the-badge">

</div>

<br>

The agent skills I use every day. They commit, pull and push, chase down failures, edit prose and code comments, and set up repositories for agents. Each one is a single `SKILL.md` in the [Agent Skills](https://agentskills.io) format, and most take a minute to read, so read before you install.

## Install

Pick from the list:

```sh
npx skills add marvinjwendt/skills
```

Or install one skill for every project:

```sh
npx skills add marvinjwendt/skills -s commit -g
```

<details>
<summary>More ways to install</summary>
<br>

| Command | What it does |
| --- | --- |
| `npx skills add marvinjwendt/skills --list` | Lists the skills, installs nothing |
| `npx skills add marvinjwendt/skills -s commit push` | Installs a few into the current project |
| `npx skills add marvinjwendt/skills -s '*' -g -y` | Installs all of them globally, no prompts |
| `npx skills use marvinjwendt/skills@commit` | Prints a prompt that uses one skill once, without installing it |

</details>

## Skills

Each skill is one folder under [`skills/`](skills). Below the table, every skill has a command that installs it for every project, together with the skills it requires.

<!-- skills:start -->
| 23 skills | What it does |
| --- | --- |
| [commit](#commit) | Commit the changes this session made, by explicit path, with a message written in the repo's own style. |
| [discuss](#discuss) | Talk an idea through with the user before building anything, and hold every change until the user explicitly says to start. |
| [fancy‑readme](#fancy-readme) | Design a polished, professional GitHub README, including its hero, dark and light SVG banners, buttons, badges, and social preview image, by showing rendered variants in chat before anything is committed. |
| [fast](#fast) | Run a task in the least wall-clock time: parallel tool calls, up to three subagents, long commands in the background, and, when the task includes a push, the push before the slow verification so CI runs meanwhile. |
| [ff](#ff) | Full and finish in one command. |
| [finish](#finish) | Carry the work to the end while the user is AFK: decide every open question yourself, verify, and leave a report with a decision log. |
| [fix‑upstream](#fix-upstream) | Fix a bug or gap in someone else's project and send it upstream as a pull request: fork, learn and follow the project's contribution conventions, develop and test inside Docker so the upstream code leaves no trace on the host, open a clean PR, then remove every local leftover. |
| [full](#full) | Implement a task completely and correctly without check-ins, to the repo's quality bar and the language's best practice, then push. |
| [grill‑me](#grill-me) | Grill the user relentlessly about a plan, decision, or idea until both sides share one understanding of it. |
| [handoff](#handoff) | Write a handoff document that summarises the current conversation, so a fresh agent can continue the work. |
| [investigate](#investigate) | Find out why something failed or behaves the way it does, using read-only commands only, and report the cause back in chat. |
| [pull](#pull) | Bring the current branch up to date by merging its upstream, keeping uncommitted work and both sides of every conflict. |
| [push](#push) | Push the current branch to its remote with this session's work committed first, or in a fresh session everything not yet pushed. |
| [quick‑html](#quick-html) | Build a single self-contained HTML file with Tailwind and CDN imports, no build step. |
| [report‑issue](#report-issue) | Report a bug in an external dependency (a library, CLI, framework, or tool someone else maintains) to its issue tracker: reproduce it on the latest release, follow the project's issue template and contributing rules, redact private data, and hand the user a link that opens the issue pre-filled. |
| [set‑up‑agents](#set-up-agents) | Set up a repository's whole agent configuration in one go, instructions and skills. |
| [set‑up‑agents‑md](#set-up-agents-md) | Make `AGENTS.md` the single source of truth for a repository's agent instructions and symlink every agent's own instruction file to it. |
| [set‑up‑skills](#set-up-skills) | Wire a repository's skills so `.agents/skills/` is the single source of truth and every agent reads it through a symlink. |
| [shutdown](#shutdown) | Shut the computer down once every other task in the session is finished. |
| [technical‑writing](#technical-writing) | Layered technical-writing standard: text size and scope, Diátaxis structure, Google developer style sentences, STE instruction rules, Global English syntax. |
| [upgrade‑deps](#upgrade-deps) | Upgrade every dependency of a project to its latest stable release, majors included: language packages, CI actions, container images, tool pins and the language runtime. |
| [what](#what) | Re-explain your last message, simpler and with more detail. |
| [writing‑comments](#writing-comments) | How code comments get written: what earns one, how it reads, the sediment to keep out, and the passes it goes through. |

### [commit](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/commit/SKILL.md)

Commit the changes this session made, by explicit path, with a message written in the repo's own style. Run it on the user's explicit request or /commit, never because a task just finished.

```sh
npx skills add marvinjwendt/skills -s commit -g
```

### [discuss](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/discuss/SKILL.md)

Talk an idea through with the user before building anything, and hold every change until the user explicitly says to start. Use on /discuss and when the user wants to discuss or think through an idea before it gets implemented.

```sh
npx skills add marvinjwendt/skills -s discuss -g
```

### [fancy-readme](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/fancy-readme/SKILL.md)

Design a polished, professional GitHub README, including its hero, dark and light SVG banners, buttons, badges, and social preview image, by showing rendered variants in chat before anything is committed. Use when asked to make a README prettier, more professional or nicer looking, to add or redo a banner, hero, logo header or badges, or to make a social preview image.

Requires [humanizer](https://github.com/blader/humanizer) and [technical-writing](#technical-writing).

```sh
npx skills add marvinjwendt/skills -s fancy-readme technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [fast](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/fast/SKILL.md)

Run a task in the least wall-clock time: parallel tool calls, up to three subagents, long commands in the background, and, when the task includes a push, the push before the slow verification so CI runs meanwhile. Use on /fast and when another skill hands off work to run fast, never because a task merely mentions speed.

Requires [push](#push), [full](#full), and [finish](#finish), and through them [commit](#commit), [technical-writing](#technical-writing), and [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s fast push full finish commit technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [ff](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/ff/SKILL.md)

Full and finish in one command. The task done to the full quality bar while the user is away.

Requires [full](#full) and [finish](#finish), and through them [push](#push), [commit](#commit), [technical-writing](#technical-writing), and [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s ff full finish push commit technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [finish](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/finish/SKILL.md)

Carry the work to the end while the user is AFK: decide every open question yourself, verify, and leave a report with a decision log. Use on /finish, when the user says they are away or asleep and expects the work done on return, and when another skill hands off unattended work.

Requires [commit](#commit) and [technical-writing](#technical-writing), and through them [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s finish commit technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [fix-upstream](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/fix-upstream/SKILL.md)

Fix a bug or gap in someone else's project and send it upstream as a pull request: fork, learn and follow the project's contribution conventions, develop and test inside Docker so the upstream code leaves no trace on the host, open a clean PR, then remove every local leftover. Use when the user wants to contribute a fix to a third-party library, CLI, framework, or tool, asks to send a patch or PR upstream, wants a bug they found fixed at the source rather than worked around, or asks to address review comments on such a PR.

Requires [commit](#commit), [report-issue](#report-issue), and [technical-writing](#technical-writing), and through them [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s fix-upstream commit report-issue technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [full](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/full/SKILL.md)

Implement a task completely and correctly without check-ins, to the repo's quality bar and the language's best practice, then push. Use on /full and when another skill hands off work that must be done in full.

Requires [push](#push), and through it [commit](#commit).

```sh
npx skills add marvinjwendt/skills -s full push commit -g
```

### [grill-me](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/grill-me/SKILL.md)

Grill the user relentlessly about a plan, decision, or idea until both sides share one understanding of it. Use on /grill-me, when the user wants to stress-test their thinking, or on any "grill" trigger phrase.

```sh
npx skills add marvinjwendt/skills -s grill-me -g
```

### [handoff](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/handoff/SKILL.md)

Write a handoff document that summarises the current conversation, so a fresh agent can continue the work. Use when the user asks for a handoff.

```sh
npx skills add marvinjwendt/skills -s handoff -g
```

### [investigate](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/investigate/SKILL.md)

Find out why something failed or behaves the way it does, using read-only commands only, and report the cause back in chat.

Requires [technical-writing](#technical-writing), and through it [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s investigate technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [pull](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/pull/SKILL.md)

Bring the current branch up to date by merging its upstream, keeping uncommitted work and both sides of every conflict.

```sh
npx skills add marvinjwendt/skills -s pull -g
```

### [push](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/push/SKILL.md)

Push the current branch to its remote with this session's work committed first, or in a fresh session everything not yet pushed. Run it on the user's explicit request or /push, never because a task just finished.

Requires [commit](#commit).

```sh
npx skills add marvinjwendt/skills -s push commit -g
```

### [quick-html](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/quick-html/SKILL.md)

Build a single self-contained HTML file with Tailwind and CDN imports, no build step. Reports, local experiment frontends, and debug UIs served by a backend.

Requires [humanizer](https://github.com/blader/humanizer) and [technical-writing](#technical-writing).

```sh
npx skills add marvinjwendt/skills -s quick-html technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [report-issue](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/report-issue/SKILL.md)

Report a bug in an external dependency (a library, CLI, framework, or tool someone else maintains) to its issue tracker: reproduce it on the latest release, follow the project's issue template and contributing rules, redact private data, and hand the user a link that opens the issue pre-filled. Use when the user found a bug in a third-party project and wants to report it, asks to draft or file an upstream issue, or asks whether a bug is worth reporting.

Requires [technical-writing](#technical-writing) and [fix-upstream](#fix-upstream), and through them [humanizer](https://github.com/blader/humanizer) and [commit](#commit).

```sh
npx skills add marvinjwendt/skills -s report-issue technical-writing fix-upstream commit -g && npx skills add blader/humanizer -s humanizer -g
```

### [set-up-agents](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/set-up-agents/SKILL.md)

Set up a repository's whole agent configuration in one go, instructions and skills. Use when asked to set up agents in a repo, to bootstrap a fresh project for agent work, or when it is unclear which parts of the setup a repo is missing.

Requires [set-up-agents-md](#set-up-agents-md) and [set-up-skills](#set-up-skills), and through them [writing-for-agents](https://github.com/mattpocock/skills).

```sh
npx skills add marvinjwendt/skills -s set-up-agents set-up-agents-md set-up-skills -g && npx skills add mattpocock/skills -s writing-for-agents -g
```

### [set-up-agents-md](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/set-up-agents-md/SKILL.md)

Make `AGENTS.md` the single source of truth for a repository's agent instructions and symlink every agent's own instruction file to it. Use when a repo has no agent instructions yet, when they live in `CLAUDE.md` as a real file, or when several instruction files have drifted apart.

Requires [writing-for-agents](https://github.com/mattpocock/skills).

```sh
npx skills add marvinjwendt/skills -s set-up-agents-md -g && npx skills add mattpocock/skills -s writing-for-agents -g
```

### [set-up-skills](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/set-up-skills/SKILL.md)

Wire a repository's skills so `.agents/skills/` is the single source of truth and every agent reads it through a symlink. Use when a repo has no skill setup yet, when skills sit in `.claude/skills/` as real files, or when a second agent should read the same skills.

```sh
npx skills add marvinjwendt/skills -s set-up-skills -g
```

### [shutdown](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/shutdown/SKILL.md)

Shut the computer down once every other task in the session is finished. For long unattended sessions while the user sleeps.

Requires [finish](#finish), and through it [commit](#commit), [technical-writing](#technical-writing), and [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s shutdown finish commit technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [technical-writing](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/technical-writing/SKILL.md)

Layered technical-writing standard: text size and scope, Diátaxis structure, Google developer style sentences, STE instruction rules, Global English syntax. Use for /technical-writing and when writing or reviewing any technical English text: PR descriptions, docs, readmes, guides, RFCs and design docs, release notes, CLI help, error strings, doc comments.

Requires [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [upgrade-deps](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/upgrade-deps/SKILL.md)

Upgrade every dependency of a project to its latest stable release, majors included: language packages, CI actions, container images, tool pins and the language runtime. Reads the changelog and migration guide of every bump above a patch, migrates the code, tests in proportion to the migration, and commits each step on its own. Use when asked to upgrade, update or bump dependencies, to get a project onto latest, or to move a project to a new major of a dependency.

Requires [commit](#commit).

```sh
npx skills add marvinjwendt/skills -s upgrade-deps commit -g
```

### [what](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/what/SKILL.md)

Re-explain your last message, simpler and with more detail. Type it again to go a level deeper.

Requires [technical-writing](#technical-writing), and through it [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s what technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```

### [writing-comments](https://github.com/MarvinJWendt/skills/blob/HEAD/skills/writing-comments/SKILL.md)

How code comments get written: what earns one, how it reads, the sediment to keep out, and the passes it goes through. Load before you write or change any comment in a source file, including doc comments (godoc, JSDoc, docstrings), file headers and TODO markers; when porting, renaming or retiring a predecessor, where comments turn into changelogs; when auditing the comments already in a file; and whenever you weigh whether something needs a comment at all.

Requires [technical-writing](#technical-writing) and [humanizer](https://github.com/blader/humanizer).

```sh
npx skills add marvinjwendt/skills -s writing-comments technical-writing -g && npx skills add blader/humanizer -s humanizer -g
```
<!-- skills:end -->

<!-- forked-skills:start -->
<!-- forked-skills:end -->

## License

[MIT](LICENSE), except for forked skills, which keep the license in their own directory.
