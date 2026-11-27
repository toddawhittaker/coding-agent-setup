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

## Quick start

```sh
git clone https://github.com/toddawhittaker/claude-setup.git
cd claude-setup
scripts/sync.sh ../my-app      # an existing git repository
cd ../my-app && git status     # read what was added, then commit it
claude
```

[docs/ADOPTING.md](docs/ADOPTING.md) has the full steps, including what to fill in and how to
get updates later.

## What is here

```
.claude/
  agents/          eleven agents, one file each
  skills/          nine skills: six that plan a project by interview
                   (project-setup, interview, vision, spec, stack,
                   doc-check), epic-run, refactor-audit and ci-speed
  hooks/           scripts Claude Code runs at fixed moments
  output-styles/   a plain-English writing style, off by default
  settings.json    turns the session hooks on; starter permissions
templates/         starter files for a project: CLAUDE.md, docs/WORKFLOW.md,
                   a decision record template, and git hooks that scan for
                   secrets and refuse AI co-author lines
scripts/sync.sh    copies all of the above into a project
docs/              how it works
```

## The team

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
| [doc-check](.claude/skills/doc-check/) | Check the vision, spec and stack against each other |
| [epic-run](.claude/skills/epic-run/) | Take an epic (one feature, built as several tasks) to a pull request ready to merge |
| [refactor-audit](.claude/skills/refactor-audit/) | Find, rank and fix code quality problems without changing behaviour |
| [ci-speed](.claude/skills/ci-speed/) | Find where continuous integration (CI) time goes and cut the waste |

The usual order is `project-setup` once, then `epic-run` for each epic in
the spec. [docs/TEAM.md](docs/TEAM.md), "The skills", says more about each.

## The ideas behind it

- **The main session orchestrates; agents do the work.** Each agent has
  one job and a fresh context, so it stays focused and cheap.
- **Write the vision, then the spec, then choose the stack, then code.**
  Agents test and review against the spec, not against what the code
  happens to do.
- **One command is the contract.** `make verify` runs the fast checks. A
  hook holds every agent that edits code to it.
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

## Trying an agent here

This repository has the team in its own `.claude/`, so `claude` started
here can use every agent. That is the quickest way to test a change to
an agent file before you sync it anywhere.

## Licence

MIT. See [LICENSE](LICENSE).
