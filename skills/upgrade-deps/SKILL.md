---
name: upgrade-deps
description: "Upgrade every dependency of a project to its latest stable release, majors included: language packages, CI actions, container images, tool pins and the language runtime. Reads the changelog and migration guide of every bump above a patch, migrates the code, tests in proportion to the migration, and commits each step on its own. Use when asked to upgrade, update or bump dependencies, to get a project onto latest, or to move a project to a new major of a dependency."
metadata:
  requires: commit
---

# Upgrade dependencies

The goal is **latest**: every dependency on its newest stable release, majors included, with the code migrated to match. A dependency stays behind only when it is blocked (see [Blocked upgrades](#blocked-upgrades)) or when the user decides to hold it.

## 1. Baseline

Run the repo's build, lint, typecheck and test tasks before touching anything, through its task runner when it has one. Write down what already fails. A failure that was there before the upgrade is not the upgrade's to fix, and it must not be mistaken for one later.

A dirty working tree gets in the way of per-step commits: say so and stop.

## 2. Inventory

Find every place a version is declared, in every workspace of a monorepo:

| Kind | Examples |
| --- | --- |
| Language packages | `package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`, `Gemfile`, `composer.json` |
| CI | GitHub Actions `uses:` refs, reusable workflows, other CI images |
| Containers | `FROM` lines, compose images, devcontainer features |
| Tool pins | `mise.toml`, `.tool-versions`, `packageManager`, `rust-toolchain.toml` |
| Runtime | the `go` directive, `engines`, `requires-python`, Rust edition and `rust-version` |

Ask each ecosystem's own tooling for the latest version (`pnpm outdated -r`, `go list -m -u all`, the registry API, the action's releases), with the package manager the lockfile declares. Every target is a stable release: prereleases, release candidates and canaries stay out.

Classify each bump:

- **patch**: `x.y.z` → `x.y.z+1`.
- **minor**: `x.y` → `x.y+1`, on a package at 1.0 or above.
- **major**: everything else. A minor bump on a 0.x package is a major, and so is any bump of a 0.x package known to break on patches.

### Pins

A version held back on purpose (an exact pin, a `resolutions`/`overrides` entry, an ignore rule in a Renovate or Dependabot config) stays only when its reason still holds. A pin with a comment or a commit message that explains it: check whether the reason still applies (the upstream fix shipped, the incompatible dependency moved on). A pin with no findable reason gets upgraded. Every pin goes into the report with its reason and what happened to it.

### Public repos

A public repo (`gh repo view --json visibility`) has users who build on whatever runtime it declares. Its runtime floor stays where it is: the `go` directive, `engines`, `requires-python`, `rust-version`, and the toolchain pins that select it. Raise it only when the user explicitly asks for a runtime upgrade. A dependency version that needs a newer runtime is blocked for the same reason, so take its highest release that still supports the current floor. Some tools raise the floor on their own (`go get` rewrites the `go` directive), so check the runtime row in the diff after every step. A private repo has no such users and gets the runtime upgrade like any other dependency.

A public repo that publishes a package also has consumers of its API. Before a dependency major changes the repo's public API (a type from that dependency appears in an exported signature, is re-exported, or its behavior is documented as part of the repo's contract), stop and ask the user. Internal changes need no approval.

## 3. Patch and minor batch

Upgrade every patch and minor bump in one go and refresh the lockfile, which also moves the transitive dependencies. Read the changelog of each minor for deprecations and behavior changes, and fix what they touch. Verify at the first test tier, then commit through the `commit` skill.

## 4. Majors, one at a time

Order the majors so each one lands on a working base:

1. The runtime and toolchain first, since newer majors often require them (see [Public repos](#public-repos) for when the runtime stays).
2. Foundations before what builds on them: the framework before its plugins, the compiler before its loaders.
3. Packages that release in lockstep (`react` and `react-dom`, a monorepo's scoped family) together as one step.

For each step:

1. **Read.** Every changelog entry between the current version and the target, not only the target's: breaking changes pile up across the majors skipped in between. Also every migration guide on the way. Sources, in order: the project's migration guide and upgrade docs, its GitHub releases, the `CHANGELOG` shipped in the package (in `node_modules` or the module cache after install), the release blog post. When the changelog is thin, diff the public API of the two versions in the installed source.
2. **Migrate.** Run the project's official codemod when one exists, then review its diff. Fix every breaking change the reading found that the code touches, deprecations included, so the next major does not start from a pile of warnings. Search the codebase for each removed or renamed API rather than waiting for the compiler, since config files, string-based lookups and dynamic imports do not fail at build time.
3. **Verify** at the tier the migration earns (see [Test tiers](#test-tiers)).
4. **Commit** through the `commit` skill, as `upgrade <package> to v<N>`, with a body that lists the migration done and the guides read.

## Test tiers

The more the code changed, the more it gets tested. Pick the highest tier that applies:

| Tier | When | Verification |
| --- | --- | --- |
| 1 | No code change: patch, minor, a major whose breaking changes miss this codebase | build, lint, typecheck, the existing test suite |
| 2 | Small migration: renames, changed signatures, moved imports | tier 1, plus focused tests for the changed call sites that the suite does not cover yet, in repos that have tests |
| 3 | Large migration: changed behavior, a new API replacing an old one, a new config format, a runtime major | tier 2, plus run the real app and exercise the affected features, and the repo's end-to-end or browser tests where it has them |

A step is done when its tier is green against the baseline: no failure that was not there before. New tests stay in the repo as real coverage.

## Blocked upgrades

A major is blocked when a peer dependency or plugin does not support it yet, when it needs a runtime the repo may not raise, or when the migration still fails after real effort. Then revert that step, stay on the highest version that works, and go on with the rest. Record the blocker with a link to the upstream issue or PR that tracks it. Every dependency installs cleanly with its peers satisfied: a blocked upgrade is reported, never forced through `--force`, `--legacy-peer-deps` or a patched dependency.

## Report

End with one table over every dependency that changed or stayed behind:

| Package | From | To | Bump | Migration | Read | Tier |
| --- | --- | --- | --- | --- | --- | --- |

`Read` links the changelog and migration guides behind the step. Below the table: the blocked upgrades with their blockers, the pins with their reasons, and anything that needs the user's follow-up. Pushing and opening a pull request are separate requests.
