# Using the team in a project

This repository is the one place the team is edited. Each project gets a
copy under its own `.claude/`, made by `scripts/sync.sh`. A copy means
the project works by itself, anyone who clones it gets the team, and
every agent file is there to read.

## What you need

- Claude Code, `git`, and `make`.
- The GitHub command-line tool `gh`, signed in (`gh auth login`). The
  epic process uses pull requests.
- `jq`, for the session hooks.
- `gitleaks`, once the git hooks are on: the pre-commit hook refuses
  every commit without it.
- Optional: `nvm`, if the project uses Node.

## First time

```sh
git clone https://github.com/toddawhittaker/claude-setup.git
cd claude-setup
scripts/sync.sh ../my-app        # my-app must already be a git repository
```

The script prints each file it adds. Then, in the project:

1. Read the changes with `git status` and commit them.
2. Open `CLAUDE.md` and fill in the parts in angle brackets. Do the same
   in `docs/WORKFLOW.md`.
3. Turn on the git hooks: `git config core.hooksPath .githooks`.
4. Start `claude` in the project and ask it to "set up the project". It
   follows the `project-setup` skill: it interviews you, then writes
   `docs/VISION.md`, the spec and the stack, one at a time, each with
   your approval.
5. The stack document says what `make verify` will run. The first epic
   creates the `Makefile` with that target. From then on the Stop hook
   holds every editing agent to it. Until the target exists, the hook
   does nothing.
6. Run the first epic: ask Claude to "run epic 1", and it follows the
   `epic-run` skill.
7. To clean up code that already works, ask Claude to "audit the code
   quality", and it follows the `refactor-audit` skill.

## What the script copies

| Kind | Files | On each sync |
|---|---|---|
| Shared | `.claude/agents/`, `.claude/skills/`, `.claude/hooks/`, `.claude/output-styles/` | Replaced with the copy from here |
| Starter | `CLAUDE.md`, `.claude/settings.json`, `docs/WORKFLOW.md`, `docs/adr/0000-template.md`, `.githooks/pre-commit`, `.githooks/commit-msg` | Written only if missing. After that they are the project's |

It also adds three lines to `.gitignore` (Claude Code's two local files
and `HANDOFF.md`), and writes the version it copied to
`.claude/team-version`.

The script stops if a shared file in the project has uncommitted
changes, because replacing it would lose them. It never deletes a file.

## Getting updates

```sh
cd claude-setup && git pull
scripts/sync.sh ../my-app
cd ../my-app && git diff          # read what changed, then commit
```

## Making it fit your project

- **Facts about your product go in your own files**, not in the shared
  agents: the "Project rules" section of `CLAUDE.md`, the security and
  design sections of `docs/SPEC.md`, and `docs/STACK.md`. Every agent
  reads them ([docs/TEAM.md, "What the agents expect from a project"](TEAM.md#what-the-agents-expect-from-a-project)).
- **An agent only your project needs** goes in your `.claude/agents/`
  under a name the shared team does not use. Add a row for it to the
  agent table in your `CLAUDE.md`.
- **Do not edit a shared file inside a project.** The next sync replaces
  it. Change it here, then sync. If the change is right for only one
  project, it is a project rule; write it in that project's `CLAUDE.md`.
- **Models**: see [docs/TEAM.md, "Changing the model an agent uses"](TEAM.md#changing-the-model-an-agent-uses).

## Permissions

The starter `.claude/settings.json` lets Claude run `make verify` and
the `gh` commands that read or open pull requests and issues without
asking each time. It does not pre-approve `gh pr merge`, so Claude asks
before it merges a task pull request. To let an epic run unattended, add
`"Bash(gh pr merge:*)"` to the `allow` list in your project's settings,
and `"Bash(git push:*)"` so merger can delete merged branches and rebuild
stacked ones.
Merging into `main` stays yours either way; the agents are told never to
do it.

## Moving an existing project onto the shared team

A project may already have agents with these names, with rules about
its product written inside them. The sync replaces those files. Before
the first sync, move the product rules into the project's `CLAUDE.md`
"Project rules" and its spec. Then sync, and read the diff for any rule
that was missed.
