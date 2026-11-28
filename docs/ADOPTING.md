# Using the team in a project

This repository is the one place the team is edited. Each project gets a
copy of each selected provider, made by `scripts/sync.sh`. A copy means
the project works by itself, anyone who clones it gets the team, and
every agent file is there to read.

## What you need

- Claude Code or Codex CLI, Python 3.11+ for the Codex role runner, `git`, and `make`.
- The GitHub command-line tool `gh`, signed in (`gh auth login`) with
  the `workflow` scope, and set up for `git push` (`gh auth setup-git`).
  The epic process uses pull requests, and the first epic pushes a CI
  workflow file.
- `git config --global user.name` and `user.email` set, with the email
  your GitHub account has, so your commits are linked to you.
- `jq`, for the session hooks.
- `gitleaks`, once the git hooks are on: the pre-commit hook refuses
  every commit without it.
- Optional: `nvm`, if the project uses Node.

The `project-setup` skill checks each of these, and that the project's
branch is named `main`, before its first commit. It fixes what it can
and tells you what to install.

## First time

```sh
git clone https://github.com/toddawhittaker/coding-agent-setup.git
cd coding-agent-setup
scripts/sync.sh ../my-app        # first install defaults to Claude; choose --provider for Codex
```

A first install defaults to Claude. To choose explicitly, pass
`--provider claude`, `--provider codex`, or `--provider both` before
the project path. Selection is additive. The short update command
discovers the installed providers from their team-version files and
refreshes all of them from the same revision.

The native CLI compatibility checks use Claude Code 2.1.332 and Codex
CLI 0.167.1. Other clients may expose different agent or hook controls.

## Using Codex or both providers

1. Commit the install. Start `codex` in the project, trust the repository,
   and review its command hooks in `/hooks`. Codex skips untrusted hooks.
   Use `.codex/start` when commands need the Node selected by `.nvmrc`.
2. Ask to “set up the project” or invoke `$project-setup`. The skill
   checks the machine and GitHub setup, then obtains the same approvals
   for vision, spec, and stack as Claude's `/project-setup`.
3. For a new dual project, edit shared project rules in `AGENTS.md`;
   `CLAUDE.md` contains just `@AGENTS.md`. If you add Claude to a project
   with an existing `AGENTS.md`, include “For Claude Code use
   .claude/team/RULES.md” in the shared guide. For an established Claude project, a new
   Codex entry points to the existing `CLAUDE.md`. Existing instruction
   files are kept. If both already contain rules, run project-setup to
   reconcile them. Keep provider-only directions in the appropriate
   entry and preserve subdirectory overrides.
4. To switch, ask the outgoing session to save its work in `HANDOFF.md`
   with the checked commit, approvals, open PRs, findings, and next step.
   Start the other CLI in the same checkout and ask it to resume. This
   local file is ignored by Git. A different clone or linked worktree
   needs the handoff supplied separately.
5. Existing `.codex/config.toml`, `.codex/hooks.json`, and
   `.codex/rules/team.rules` are starters. Compare retained copies with
   this repository; merge the entries you want and review changed hook
   definitions in `/hooks`. The rules cover selected GitHub operations.
   Make targets use the site's sandbox and approval policy.
   See [hook differences](HOOKS.md#codex-cli).

## Claude Code onboarding

The script prints each file it adds. Then, in the project:

1. Read the changes with `git status` and commit them.
2. Turn on the git hooks: `git config core.hooksPath .githooks`.
3. Start `claude` in the project and ask it to "set up the project". It
   follows the `project-setup` skill: it writes a short `CLAUDE.md`,
   interviews you, then writes `docs/VISION.md`, the spec and the stack,
   one at a time, each with your approval. It fills in `CLAUDE.md` and
   `docs/WORKFLOW.md` as each is approved.
4. The team's process rules are in `.claude/team/RULES.md`, which every
   sync updates. `CLAUDE.md` points to it and never copies from it.
5. The stack document says what `make verify` will run. The first epic
   creates the `Makefile` with that target. From then on the Stop hook
   holds every editing agent to it, or to the quicker `make verify-fast`
   if the project defines one. Until a target exists, the hook does
   nothing.
6. Run the first epic: ask Claude to "run epic 1", and it follows the
   `epic-run` skill.
7. To clean up code that already works, ask Claude to "audit the code
   quality", and it follows the `refactor-audit` skill.

## What the script copies

| Kind | Files | On each sync |
|---|---|---|
| Shared | `.claude/agents/`, `.claude/skills/`, `.claude/hooks/`, `.claude/output-styles/`, `.claude/team/` | Replaced with the copy from here |
| Starter | `.claude/settings.json`, `docs/WORKFLOW.md`, `docs/REVIEW.md`, `docs/adr/0000-template.md`, `.githooks/pre-commit`, `.githooks/commit-msg`, `.githooks/ai-credit.pattern` | Written only if missing. After that they are the project's |

Codex installs managed `.agents/skills/`, `.codex/agents/`,
`.codex/hooks/`, `.codex/team/`, `.codex/start`, and `.codex/run-role`.
It adds the shared handoff ignore and records `.codex/team-version`.
The installer creates missing Codex and dual-project entry files.
Existing entries are always project-owned.

For Claude it also adds three lines to `.gitignore` (Claude Code's two local files
and `HANDOFF.md`), and writes the version it copied to
`.claude/team-version`.

The script stops if a shared file in the project has uncommitted
changes, because replacing it would lose them. It never deletes a file.

## Getting updates

```sh
cd coding-agent-setup && git pull
scripts/sync.sh ../my-app
cd ../my-app && git diff          # read what changed, then commit
```

A starter file is the project's own, so the sync never replaces it. It
prints `kept` for each one that differs from the copy here, followed by
what the copy here gained since the version the project last synced
(the commit in `.claude/team-version` or `.codex/team-version`). Bring
over the parts you want by hand. When that commit is not in your clone
of this repository, the sync names the file to compare with instead.

## Making it fit your project

- **Facts about your product go in your own files**, not in the shared
  agents: the "Project rules" section of `CLAUDE.md`, the security and
  design sections of `docs/SPEC.md`, `docs/STACK.md`, and
  `docs/REVIEW.md` for what your testers and reviewers should look for.
  The agents read them ([docs/TEAM.md, "What the agents expect from a project"](TEAM.md#what-the-agents-expect-from-a-project)).
- **An agent only your project needs** goes in your `.claude/agents/`
  under a name the shared team does not use. Its description tells the
  orchestrator when to use it.
- **Do not edit a shared file inside a project.** The next sync replaces
  it. Change it here, then sync. If the change is right for only one
  project, it is a project rule; write it in that project's `CLAUDE.md`.
- **Models**: see [docs/TEAM.md, "Changing the model an agent uses"](TEAM.md#changing-the-model-an-agent-uses).

## Permissions

The starter `.claude/settings.json` lets Claude run `make verify`,
`make verify-fast` and the `gh` commands that read pull requests, issues
and CI runs, or open a pull request or an issue, without asking each
time. It does not pre-approve `gh pr merge`, so Claude asks before it
merges a task pull request. To let an epic run with fewer stops, add
`"Bash(gh pr merge:*)"` to the `allow` list in your project's settings,
and `"Bash(git push:*)"` so merger can delete merged branches and rebuild
stacked ones. Claude still asks before other commands, such as the
project's own test targets; add those as you meet them.
Merging into `main` stays yours either way; the agents are told never to
do it.

## Moving an existing project onto the shared team

A project may already have agents with these names, with rules about
its product written inside them. On first adoption the sync reports a collision. After moving project rules, choose `--replace-existing` to adopt committed same-name files. Before
the first sync, move what those agents held into the project's own
files. Each kind of material has one home:

- **A rule the product never bends** goes in `CLAUDE.md`, "Project
  rules", a line or two each. That file is capped at 150 lines.
- **A requirement** goes in the spec.
- **What an agent looked for** goes in `docs/REVIEW.md`, under the
  heading for its role: the invariants a tester hunted, the order a
  code reviewer ranked defects in, a security reviewer's trust zones
  and threat assumptions, the product's accessibility and design
  checks, and the list of choices that are hard to undo. This is
  usually the longest part. The sync writes a starter with one section
  per role; if you sync first with the old agents renamed, fill it in
  from them.

Then sync, and read the diff for anything that was missed.

The Claude-only sync leaves `CLAUDE.md` to project-setup. If the project has none,
ask Claude to write one in the shape of
`.claude/skills/project-setup/CLAUDE-FORMAT.md`. If it has one that
copies the team's process rules, ask Claude to replace that copy with
the pointer to `.claude/team/RULES.md`, keeping the project's own
rules.

The sync also keeps the project's own copy of each starter file, so
five more things are left to do by hand:

- **Settings.** If the project already had `.claude/settings.json`, the
  team's session hooks are off. Copy the `hooks` block from this
  repository's `.claude/settings.json` into it, and the `attribution`
  and `permissions` entries you want.
- **`docs/WORKFLOW.md`.** A new copy has parts in angle brackets; fill
  them in from how the project already works. If the project had its
  own, give it the starter's section headings, because the agents cite
  them.
- **`docs/REVIEW.md`.** A new copy has one part in angle brackets per
  role. Fill each in from the project's old agents, or write "Nothing
  particular to this product." An agent ignores a part left in angle
  brackets.
- **The planning documents.** The agents read `docs/VISION.md`,
  `docs/SPEC.md` and `docs/STACK.md`. Ask Claude to write each with the
  `vision`, `spec` and `stack` skills, in that order, describing the
  product as it is.
- **`make verify`.** Add a `verify` target that runs the project's
  local checks. Until it exists, the Stop hook does nothing.
