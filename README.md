[![coding-agent-setup](docs/images/logo-light.svg)](docs/images/logo-light.svg#gh-light-mode-only)[![coding-agent-setup](docs/images/logo-dark.svg)](docs/images/logo-dark.svg#gh-dark-mode-only)

# A web application team for Claude Code and Codex

A ready-made set of agents, skills, and hooks for building
web applications: an architect, a builder, a tester, a debugger, a
designer, four reviewers, and the process that ties them together. The
agents name no product, framework or host, so one team serves every
project.

Install Claude Code, Codex CLI, or both in a project. Each installation is
a copy that travels with the repository. With both installed you can plan
with one provider and build or review with the other. Both use the same
project decisions, Git history, verification commands, and handoff.

You can also ask either assistant to “Add the team from
https://github.com/toddawhittaker/coding-agent-setup to this project for both
providers.” See [Instructions for AI agents](#instructions-for-ai-agents).

## Before you start

Install your chosen CLI, Python 3.11+ for the Codex role runner, `git`, `make`, `jq`, and the GitHub command-line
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
git clone https://github.com/toddawhittaker/coding-agent-setup.git
cd coding-agent-setup
# Choose one command. The target must be the root of a Git repository.
scripts/sync.sh --provider claude ../my-app
scripts/sync.sh --provider codex ../my-app
scripts/sync.sh --provider both ../my-app
```

Review and commit the installed files. Start `claude` or `codex` in the
project and say “set up the project.” With Codex, trust the project and
review the installed hooks in `/hooks`. Use `.codex/start` for projects
with an nvm-managed Node version. To change providers mid-task, ask the
current session to checkpoint, then ask the other to resume in the same
checkout. [Installation and updates](docs/ADOPTING.md) cover existing
project settings and how the two root instruction files work together.

A first install with `scripts/sync.sh ../my-app` defaults to Claude.
The same command updates every previously installed provider. Passing
another provider adds it to the project.

## What is here

```
team/              editable role prompts, skills, rules, style and shared hooks
.codex/            Codex role profiles, rules, hooks and CLI launchers
.agents/skills/    Codex skill discovery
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
                   docs/REVIEW.md, a decision record template, and git hooks that scan for
                   secrets and refuse AI co-author lines
scripts/sync.sh    copies all of the above into a project
docs/              how it works
```

To change how the builder works, edit `team/agents/builder.md`. To change
the interview procedure for both providers, edit `team/skills/interview/SKILL.md`.
Run `make render` and commit the source and generated files together.
CI runs `make verify` and flags a native copy that differs from its source.
Provider-specific model choices, tool settings and wording live under
`team/providers/`.

## The team

An agent is a separate session with one job, its own instructions and a
fresh context. The main session hands it a task and gets back only the
result, so the main conversation stays short and focused. Each provider assigns a model and reasoning effort by role. Codex uses
GPT-6.2 Sol for most work and GPT-6.2 Astra for architecture and security
review. The [team guide](docs/TEAM.md#the-agents) lists both providers' defaults.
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
after a slash in Claude, such as `/project-setup`, or with `$project-setup` in Codex.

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

The following table describes the Claude adapter. A hook is a script Claude Code runs at a fixed moment, such as when a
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

Codex uses native events for verification, handoff warnings, timestamps, and
context alerts. Its active-turn checkpoint and Node launcher are described
in [the hook guide](docs/HOOKS.md#codex-cli).

Two git hooks in [templates/.githooks/](templates/.githooks/) run when
you commit: one refuses a commit that contains something shaped like a
password or key, and one refuses a message that credits an AI assistant.

## The output style

An output style changes how Claude writes to you.
[plain-english](.claude/output-styles/plain-english.md) writes for the reader
on the `Reader:` line in the project's or your own
`CLAUDE.md`, or with none for a smart reader new to
software engineering: it leads with the answer, explains each technical
term the first time for a new reader, and gives choices
with a recommendation. It is off by default. Use `/config` in Claude. For
Codex, add “Follow .codex/team/plain-english.md for user-facing replies”
to the Codex entry in your project instructions.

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
- [AGENTS.md](AGENTS.md): the shared maintainer instructions. Claude imports these through `CLAUDE.md`.

## Instructions for AI agents

If a person asked you to add this team to their project, or to update
the team in a project that already has it, follow these steps. Run no
other script from this repository.

1. **Find the project.** It is the folder the person is working in. If
   it is not a git repository, run `git init` there.
2. **Select the providers.** Use the person's selection. For a new
   installation with no preference, use the CLI the person is running.
   For an update, use the short command to update installed providers.
   The version markers are `.claude/team-version` and `.codex/team-version`.
3. **Check existing content.** Before adopting a nonempty project for
   the first time, explain that same-name team files are managed and
   project settings and root instructions belong to the project. Ask
   before adopting it. On a collision, show the affected paths and move
   project-specific rules with the owner's agreement. Only use
   `--replace-existing` when the owner agrees to replace committed files.
4. **Install.** Clone this repository into a temporary folder outside
   the project. Run its `scripts/sync.sh` with the selection and project
   root. Show the output. If dirty managed files block the update, let
   the person commit or discard their changes. Remove your temporary clone.
5. **Commit and start.** Stage only the paths printed as new or updated.
   Leave unrelated changes and kept starters alone. Commit the install.
   Restart the chosen CLI. For Codex, explain project and hook trust.
   On an existing project, review the retained settings and root-guide
   ownership with the person. Then run the project-setup skill.

## Trying an agent here

Run either CLI in this repository. Make shared prompt changes under
`team/`, run `make render`, then `make verify`. Both installed
formats are checked in for discovery and inspection.

## Licence

MIT. See [LICENSE](LICENSE).
