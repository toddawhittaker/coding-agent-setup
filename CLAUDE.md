# CLAUDE.md

Guidance for Claude Code in this repository. It holds a shared team of
Claude Code agents, skills and hooks for building web applications, and
the script that copies them into other projects. Keep this file under
100 lines. It holds only pointers and process rules; what the
team is and how it works belongs under `docs/`.

## Where things are documented

- `README.md`: what this is and the quick start. Written for someone
  seeing it for the first time.
- `docs/TEAM.md`: each agent, how work flows between them, what they
  expect from a project, and what belongs in a project instead of here.
- `docs/ADOPTING.md`: how a project gets the team, updates it, and
  tailors it. Also what `scripts/sync.sh` copies and what it never
  touches.
- `docs/HOOKS.md`: each hook, when it runs, what it needs, how to turn it
  off; the output style.
- `docs/SELFTEST.md`: how to check that the reviewers still catch planted
  defects. The fixtures are in `tests/review-fixtures/`.

## Layout

- `.claude/agents/`, `.claude/skills/`, `.claude/hooks/`,
  `.claude/output-styles/`, `.claude/team/`: the **shared** files.
  `sync.sh` replaces a project's copy of these on every sync. A
  project's `CLAUDE.md` is written by the `project-setup` skill, never
  copied.
- `.claude/settings.json` and everything under `templates/`: **starter**
  files. `sync.sh` writes them only when the project has none.
- `scripts/sync.sh` copies; `scripts/check.sh` is what `make verify` runs.

## Rules for changing the team

- This repository is the only place a shared file is edited. When a
  project's copy has a good change, bring the change here, then sync.
- Shared files name no product, framework, language or cloud. Three
  exceptions: GitHub, where pull requests live; Dockerfiles and compose
  files, because a container is the team's default packaging; and the
  optional hooks for projects that use Node. A rule that is true for one
  project belongs in that project's `CLAUDE.md` or spec. If an agent
  needs a project fact, it reads it from the files listed in
  docs/TEAM.md, "What the agents expect from a project".
- The agents cite sections of a project's `docs/WORKFLOW.md` and
  `CLAUDE.md` by heading, and `.claude/team/RULES.md` too. If you rename
  a heading in `templates/`, `.claude/team/RULES.md` or
  `.claude/skills/project-setup/CLAUDE-FORMAT.md`, grep the agents and
  the skills for the old name.
- Agent files use the model aliases `opus`, `sonnet` and `haiku`, never a
  dated model ID.
- Add an agent only when a job keeps coming up that no existing agent
  covers (docs/TEAM.md, "What belongs here and what belongs in a
  project").
- Every file states principles and current rules, never history. Do not
  name a person, another project, a tool or skill that is not in this
  repository, or where something came from. Git history holds that.
- When an agent, hook or skill is added, removed or renamed, update the
  tables in docs/TEAM.md, docs/HOOKS.md, `README.md` and
  `.claude/team/RULES.md` when it names it, in the same change.
- A Claude Code hook must exit 0 and do nothing when its tool or its
  input is missing. A broken hook stops a session; a skipped one does
  not. The git hooks refuse a commit they cannot check, on purpose.
- Write for a reader new to the project: plain English, short
  sentences, and a term or abbreviation spelled out the first time.

## Keeping your place

If `HANDOFF.md` exists at the repository root, read it first: it holds
the resume point of unfinished work. Its first line names the branch
the work is on (`Branch: <name>`). Keep it current during long work, in
the same batch of tool calls as other work, and delete it when the work
is done. Task status never goes in memory.

## Checking a change

- `make verify` checks frontmatter, the settings file, and the shell
  scripts. It must pass before a commit. GitHub also runs it on every
  push to `main` and every pull request (`.github/workflows/verify.yml`).
- After changing `scripts/sync.sh` or the list of shared files, run it
  against a throwaway repository (`git init` in the scratchpad) and read
  its output: once into an empty repository, and again after committing.
- After changing a reviewer agent, run the self-test in docs/SELFTEST.md.
- After changing any other agent, start `claude` here and give that
  agent a small real task. A file that passes `make verify` can still be
  a bad prompt.

## Review and merge rules

- Do not run `scripts/sync.sh` against a project unless the user names
  it. It replaces files there.
- Commit on a branch and open a pull request without asking; merging
  into `main` is the user's decision. Never `git add -A`; stage paths
  explicitly. A commit message credits no AI assistant.
- Enable the git hooks once per clone, so the repository checks itself:
  `git config core.hooksPath templates/.githooks`.
- Other people pull from `main`, so it must always work. Larger changes
  go on a branch and reach `main` by pull request, squash-merged once
  the `verify` check passes.
