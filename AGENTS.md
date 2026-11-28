# Maintainer instructions

Maintainer guidance for this repository. It holds a shared team of
Claude Code and Codex agents, skills and hooks for building web
applications, and the script that copies them into other projects. Keep
this file under 100 lines. It holds only pointers and process rules;
what the team is and how it works belongs under `docs/`.

## Where things are documented

- `README.md`: what this is and the quick start, for a first-time reader.
- `docs/TEAM.md`: each agent, how work flows between them, what they
  expect from a project, and what belongs in a project instead of here.
- `docs/ADOPTING.md`: how a project gets the team, updates and tailors
  it, and what `scripts/sync.sh` copies and never touches.
- `docs/HOOKS.md`: each hook, when it runs, what it needs, how to turn
  it off; the output style.
- `docs/SELFTEST.md`: how to check that the reviewers still catch planted
  defects. The fixtures are in `tests/review-fixtures/`.

## Layout

- `team/` holds the editable prompts, skills, rules, style, shared hook
  code, and provider substitutions. Run `make render` after edits.
- `.claude/`, `.agents/skills/` and `.codex/` are the native install
  trees. Provider-only hooks, launchers and settings live directly in
  their native tree. The generated paths are listed by scripts/render.py.
- `scripts/sync.sh` copies managed files, creates missing starters and
  keeps project-owned settings and instructions. See docs/ADOPTING.md.
- `make verify` checks native files against their sources and exercises
  the installer and hooks in disposable Git repositories.

## Rules for changing the team

- This repository is the only place a shared file is edited. When a
  project's copy has a good change, bring the change here, then sync.
- Shared files name no product, framework, language or cloud. Three
  exceptions: GitHub, where pull requests live; Dockerfiles and compose
  files, because a container is the team's default packaging; and the
  optional hooks for projects that use Node. A rule that is true for one
  project belongs in that project's shared instruction file or spec. If an agent
  needs a project fact, it reads it from the files listed in
  docs/TEAM.md, "What the agents expect from a project".
- The agents cite sections of a project's `docs/WORKFLOW.md`,
  `docs/REVIEW.md` and instruction file by heading. When renaming a heading in `templates/`,
  `team/rules/RULES.md` or `team/skills/project-setup/GUIDE-FORMAT.md`,
  search the shared agents and skills for the old heading.
- Claude agent files use the model aliases `opus`, `sonnet` and `haiku`, never a
  dated model ID.
- Add an agent only when a job keeps coming up that no existing agent
  covers (docs/TEAM.md, "What belongs here and what belongs in a
  project").
- Every file states principles and current rules, never history. Do not
  name a person, another project, a tool or skill that is not in this
  repository, or where something came from. Git history holds that.
- When an agent, hook or skill is added, removed or renamed, update the
  tables in docs/TEAM.md, docs/HOOKS.md, `README.md` and
  `team/rules/RULES.md` when it names it, in the same change.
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
- After changing any other agent, start each affected CLI here and give the
  agent a small real task. A file that passes `make verify` can still be
  a bad prompt.

## Review and merge rules

- Do not run `scripts/sync.sh` against a project unless the user names
  it. It replaces files there.
- Commit on a branch and open a pull request without asking; merging
  into `main` is the user's decision. Never `git add -A`; stage paths
  explicitly. A commit message credits no AI assistant.
- Write commits and pull requests as the author: first person or about
  the change, never "the user" or the author's name.
- Enable the git hooks once per clone, so the repository checks itself:
  `git config core.hooksPath templates/.githooks`.
- Other people pull from `main`, so it must always work. Larger changes
  go on a branch and reach `main` by pull request, squash-merged once
  the `verify` check passes.
