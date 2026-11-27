<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo-dark.svg">
  <img src="docs/images/logo-light.svg" alt="claude-setup" width="316" height="80">
</picture>

# A Claude Code team for building web apps

A ready-made set of Claude Code agents, skills, and hooks for building
web applications: an architect, a builder, a tester, a debugger, a
designer, four reviewers, and the process that ties them together. The
agents name no product, framework or host, so one team serves every
project.

You copy it into a project with one script. After that the project has
the whole team under its own `.claude/` folder.

You can also ask Claude Code to do it: start it in your project's folder
and say "Add the team from https://github.com/toddawhittaker/claude-setup
to this project." It follows [Instructions for AI agents](#instructions-for-ai-agents).

## Before you start

You need Claude Code, `git`, `make`, `jq`, and the GitHub command-line
tool `gh`, signed in with `gh auth login` and set up for `git push`
with `gh auth setup-git`. Git needs your name and email
(`git config --global user.name` and `user.email`), using the email your
GitHub account has. Setting up a project checks all of these. Once the git hooks are on,
`gitleaks` is required too: the secret scan refuses every commit without
it. `nvm` is optional, for projects that use Node.
The hooks are written for Linux, including Windows Subsystem for Linux.
On macOS, two of them need GNU coreutils (`brew install coreutils`) to
show the conversation's size.

## Quick start

```sh
git clone https://github.com/toddawhittaker/claude-setup.git
cd claude-setup
scripts/sync.sh ../my-app      # an existing git repository
cd ../my-app && git status     # read what was added, then commit it
claude
```

To get updates later, pull this repository and run `scripts/sync.sh`
again. Each sync replaces the project's agents, skills, hooks, output
style and team rules with the copies from here, so change those here,
not in the project. It never touches `CLAUDE.md` or the starter files
(`.claude/settings.json`, `docs/WORKFLOW.md`); once written, those
belong to the project.

[docs/ADOPTING.md](docs/ADOPTING.md) has the full steps, including what to fill in after the
first sync.

## What is here

```
.claude/
  agents/          eleven agents, one file each
  skills/          nine skills: six that plan a project by interview
                   (project-setup, interview, vision, spec, stack,
                   doc-check), epic-run, refactor-audit and ci-speed
  hooks/           scripts Claude Code runs at fixed moments
  output-styles/   a plain-English writing style, off by default
  team/RULES.md    the team's process rules; a project's CLAUDE.md points here
  settings.json    turns the session hooks on; starter permissions
templates/         starter files for a project: docs/WORKFLOW.md,
                   a decision record template, and git hooks that scan for
                   secrets and refuse AI co-author lines
scripts/sync.sh    copies all of the above into a project
docs/              how it works
```

## The team

An agent is a separate Claude with one job, its own instructions and a
fresh context. The main session hands it a task and gets back only the
result, so the main conversation stays short and focused. Each agent
names the model its job needs: searching runs on the smallest, merging
on a mid-sized one, and design, building and review on the largest.
A reviewer also starts
without the builder's assumptions, so it judges the change as written
rather than as intended.

| Agent | Job |
|---|---|
| [Explore](.claude/agents/Explore.md) | Finds where things are, on the smallest model |
| [architect](.claude/agents/architect.md) | Designs before code is written; never edits |
| [builder](.claude/agents/builder.md) | Implements one scoped change |
| [tester](.claude/agents/tester.md) | Proves what must be true with tests |
| [debugger](.claude/agents/debugger.md) | Finds the root cause of a failure |
| [ui-designer](.claude/agents/ui-designer.md) | Builds screens from what the user is trying to do |
| [code-reviewer](.claude/agents/code-reviewer.md) | Bugs first, then simpler alternatives |
| [security-reviewer](.claude/agents/security-reviewer.md) | Access control, injection, secrets |
| [a11y-reviewer](.claude/agents/a11y-reviewer.md) | Keyboard, screen reader, contrast, phone use |
| [devops-reviewer](.claude/agents/devops-reviewer.md) | Build, deploy, config, database migrations |
| [merger](.claude/agents/merger.md) | Lands finished pull requests |

[docs/TEAM.md](docs/TEAM.md) says how they work together, what each expects from your
project, and what belongs in a project instead of here.

## The skills

A skill is a written procedure that the main session follows with you.
An agent does one job in a separate context; a skill is how the main
session works through a larger job, calling agents as it goes. You start
one by asking for the job ("set up a new project") or by typing its name
after a slash, such as `/project-setup`.

| Skill | Use it to |
|---|---|
| [project-setup](.claude/skills/project-setup/) | Plan a new project from the beginning, one document at a time |
| [interview](.claude/skills/interview/) | Settle the decisions behind a plan in short rounds of questions |
| [vision](.claude/skills/vision/) | Write `docs/VISION.md`: who the product is for and what it will not do |
| [spec](.claude/skills/spec/) | Write `docs/SPEC.md`: numbered requirements and the ordered list of epics |
| [stack](.claude/skills/stack/) | Write `docs/STACK.md`: the tools, each with a plain reason |
| [doc-check](.claude/skills/doc-check/) | Check the vision, spec and stack against each other, and keep `CLAUDE.md` short |
| [epic-run](.claude/skills/epic-run/) | Take an epic (one feature, built as several tasks) to a pull request ready to merge |
| [refactor-audit](.claude/skills/refactor-audit/) | Find, rank and fix code quality problems without changing behaviour |
| [ci-speed](.claude/skills/ci-speed/) | Find where continuous integration (CI) time goes and cut the waste |

The usual order is `project-setup` once, then `epic-run` for each epic in
the spec. [docs/TEAM.md](docs/TEAM.md), "The skills", says more about each.

## The hooks

A hook is a script Claude Code runs at a fixed moment, such as when a
session starts or when Claude finishes a turn. Claude does not choose to
run it, so a hook is how you get behaviour that happens every time.

| Hook | What it does |
|---|---|
| [verify-on-stop.sh](.claude/hooks/verify-on-stop.sh) | Runs `make verify-fast` (or `make verify` when there is none) when an agent that edits code tries to finish, and sends it back if the check fails |
| [use-node.sh](.claude/hooks/use-node.sh) | Uses the Node version named in `.nvmrc`, if there is one |
| [idle-checkpoint.sh](.claude/hooks/idle-checkpoint.sh) | After 50 idle minutes, has Claude save its place to `HANDOFF.md` |
| [context-alert.sh](.claude/hooks/context-alert.sh) | Tells you when the conversation is getting long |
| [turn-stamp.sh](.claude/hooks/turn-stamp.sh) | Prints the time and context size after each turn |
| [handoff-check.sh](.claude/hooks/handoff-check.sh) | Tells you when `HANDOFF.md` looks finished, so an old one does not mislead the next session |

Two git hooks in [templates/.githooks/](templates/.githooks/) run when
you commit: one refuses a commit that contains something shaped like a
password or key, and one refuses a message that credits an AI assistant.

## The output style

An output style changes how Claude writes to you.
[plain-english](.claude/output-styles/plain-english.md) is written for a
smart reader who is new to software engineering: it leads with the
answer, explains each technical term the first time, and gives choices
with a recommendation. It is off by default; turn it on with `/config`.

[docs/HOOKS.md](docs/HOOKS.md) says what each hook needs, how to turn one
off, and how to turn the output style on for a whole project.

## The ideas behind it

- **The main session orchestrates; agents do the work.** Each agent has
  one job and a fresh context, so it stays focused and cheap.
- **Write the vision, then the spec, then choose the stack, then code.**
  Agents test and review against the spec, not against what the code
  happens to do.
- **One command is the contract.** `make verify` runs a project's local
  checks. A hook holds every agent that edits code to it, or to the
  quicker `make verify-fast` where a project defines one.
- **Reviewers report; they do not fix.** A finding needs a concrete
  scenario or a concrete simpler alternative, or it is not reported.
- **You decide what merges into `main`.** Agents prepare the pull request
  and stop.
- **Build only what was asked, and prefer the boring solution.**

## Documentation

- [docs/ADOPTING.md](docs/ADOPTING.md): put the team in a project, update it, tailor it.
- [docs/TEAM.md](docs/TEAM.md): each agent and skill, the flow of work, models and cost.
- [docs/HOOKS.md](docs/HOOKS.md): each hook, what it needs, how to turn it off; the
  output style.
- [docs/SELFTEST.md](docs/SELFTEST.md): how to check the reviewers against changes with a
  known defect planted in them.
- [CLAUDE.md](CLAUDE.md): the rules for changing this repository itself.

## Instructions for AI agents

If a person asked you to add this team to their project, or to update
the team in a project that already has it, follow these steps. Run no
other script from this repository.

1. **Find the project.** It is the folder the person is working in. If
   it is not a git repository, run `git init` there.
2. **Look before you copy.** If the folder already has `.claude/team-version`,
   this is an update: tell the person that the team's agents, skills,
   hooks, output style and process rules will be replaced with the
   current copies, and go on. Otherwise, if the folder has any files besides `.git` and a
   starting `README`, `LICENSE` or `.gitignore`, stop and warn the person in plain words before doing anything. Say what
   the copy will do to an existing project:
   - Files in `.claude/agents/`, `.claude/skills/`, `.claude/hooks/`,
     `.claude/output-styles/` and `.claude/team/` that share a name with
     the team's are replaced. Any rules about their product written in
     those files are lost from the working copy (git history keeps the
     old version).
   - Their own `CLAUDE.md`, `.claude/settings.json` and
     `docs/WORKFLOW.md` are kept as they are. So the team's session
     hooks are not turned on until the settings are merged by hand, and
     their `CLAUDE.md` does not point to the team's process rules until
     it is updated as docs/ADOPTING.md describes.
   - Three lines are added to `.gitignore`, and `.claude/team-version`
     is written. Nothing is deleted.

   Recommend committing their work first, and point them to
   [docs/ADOPTING.md, "Moving an existing project onto the shared team"](docs/ADOPTING.md#moving-an-existing-project-onto-the-shared-team).
   Go on only if they say yes.
3. **Copy the team.** Clone this repository into a new temporary folder
   outside the project, run its `scripts/sync.sh` with the project's
   path, and show the person the output. Then delete the temporary
   folder. If the clone fails, the person may not have access to this
   repository; say so and stop. If the script stops because files it
   would replace have uncommitted changes, show the person which, and
   let them commit or discard them.
4. **Commit.** Stage, each by path, the files the script marked `new` or
   `updated`, `.gitignore` if it added lines there, and
   `.claude/team-version`. Leave a file it marked `kept` alone: that one
   is the person's own. Commit with the message "Add the Claude Code
   team" (or "Update the Claude Code team").
5. **Hand over.** Agents and skills load when a session starts, so tell
   the person to quit Claude Code and start it again in this folder. On
   a new project, they then say "set up the project". On an existing
   one, they first update `CLAUDE.md` as docs/ADOPTING.md describes.

## Trying an agent here

This repository has the team in its own `.claude/`, so `claude` started
here can use every agent. That is the quickest way to test a change to
an agent file before you sync it anywhere.

## Licence

MIT. See [LICENSE](LICENSE).
