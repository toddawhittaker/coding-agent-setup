# The team

Eleven agents, nine skills. Each agent has one job and a description that
guides role selection. Claude uses `.claude/agents/` and `.claude/skills/`.
Codex uses `.codex/agents/` and `.agents/skills/`. Edit their common
source under `team/` and run `make render`.

## Choosing a runtime

The agent table lists each provider's model and reasoning effort. Codex
names its search role `team-explorer`. Sol and Astra refer to GPT-6.2.
For a debugger that has exhausted a line of inquiry on Sol high, pass
its findings to Astra high for a fresh diagnosis. Configure Codex roles
independently in `team/providers/codex.json`. An account must have
access to the selected model. A model change is a deliberate project
choice. Pass an explicit project override to the runner with `--model`
and `--effort`.

A Codex child normally inherits its parent's checkout and permissions.
Use the project's `.codex/run-role <name>` with the task on standard input
for a read-only reviewer or a client without named-role dispatch. A
writer started by the runner requires a separate linked worktree, its
assigned branch, and its approved base commit. The runner selects the
role's model and evaluates the same verification command after an edit.
For UI inspection use `.codex/run-role ui-designer --read-only`.
Read the provider's team rules before delegating. Project-specific roles
can live beside the supplied profiles under a different name.

## How the work flows

The main session is the **orchestrator**. It talks to you, writes
prompts, starts agents, checks what they claim, and reports. It does not
write the code itself. That keeps its context small and its attention on
you.

A feature moves through the team like this:

1. **Explore** finds where things are, on the smallest model, and hands
   paths on.
2. **architect** designs where the new code goes and what each parallel
   task owns. It does not edit.
3. **builder**, **tester** and **ui-designer** each take a task with its
   own files, in its own git worktree (a second checkout of the
   repository, so agents do not overwrite each other).
4. **merger** lands the finished task pull requests into the epic branch.
5. **code-reviewer** runs on every task. **security-reviewer**,
   **a11y-reviewer** and **devops-reviewer** run when the task touches
   their area. Reviewers report; they never fix.
6. **debugger** takes any failure whose cause is unknown, with a time
   limit, so the rest of the work keeps moving.
7. You review once, at the epic pull request, and you merge `main`.

The `epic-run` skill is the step-by-step version of this list.

Agents commit on their branches and open pull requests without asking;
the only step that waits for you is a merge into `main`. A one-off
change that belongs to no epic skips the epic: it goes on a short branch
cut from `main`, with a pull request into `main` for you to merge.

The `refactor-audit` skill is for improving code that already works. It
has architect audit each area, sorts what comes back into refactorings,
defects and matters of taste, ranks the refactorings, and runs the
approved ones through `epic-run` as a batch of fixes. A refactoring
never changes behaviour; a defect it uncovers becomes its own task.

The `ci-speed` skill is for continuous integration (CI) that has grown
slow. merger times the CI run after each batch it lands, and suggests
the skill when a full run is over the target in the project's
`docs/WORKFLOW.md`. The skill measures recent runs, ranks the waste,
runs the approved changes through `epic-run`, and keeps a change only
when the next runs show it saved time.

## Keeping your place

Long work outlives one session. The orchestrator keeps a file,
`HANDOFF.md`, at the root of the project: the branch the work is on,
a resume point, and a log of dated lines below. A new session reads it
first. Git ignores it, and it is deleted when the work is merged. A
file left behind is caught at the next session start: `handoff-check.sh`
tells the user once its branch is merged, or once it has sat unchanged
for a week (docs/HOOKS.md).

Two rules keep this cheap and tidy:

- **Write it beside other work.** Every tool call that is made by itself
  costs a full re-read of the conversation. The same call made in a
  batch with others costs almost nothing.
- **Memory is for what stays true.** A preference, a rule, where
  something lives. Task status in memory is loaded into every later
  session and is out of date by the next day.

## Searching is the cheap agent's job

Claude Code has a built-in search agent called Explore, and it runs on
whatever model the session uses. The team's agent has the same name on
purpose: it takes the built-in one's place, so every search that is
handed off runs on the smallest model instead. Two habits make the most
of it. The orchestrator runs Explore before it writes a prompt whose
files it cannot name. And an agent that needs a sweep across many files
hands that to Explore, and looks up a single known file itself.

## The skills

A skill is a written procedure that the main session follows. An agent
does one job in a separate context; a skill is the main session's own
way of working through a job with you.

| Skill | Use it to |
|---|---|
| `project-setup` | Plan a new project from the beginning. It runs `vision`, `spec` and `stack` in order, stopping for your approval after each, then `doc-check` |
| `interview` | Settle the decisions behind a plan, in short rounds of questions. Each question has options, a recommendation, and a reason that teaches. The next three call it |
| `vision` | Write `docs/VISION.md`: who the product is for, the problem, principles, constraints, non-goals |
| `spec` | Write `docs/SPEC.md`: stories, numbered requirements, security, accessibility, epics. Also adds a feature later |
| `stack` | Write `docs/STACK.md`. It asks only what you will live with (cost, upkeep, where data is kept), then recommends one set of tools with a plain reason for each |
| `doc-check` | Check the three documents against each other, and `CLAUDE.md` against them. The check changes nothing; fixes go through each document's own skill |
| `epic-run` | Take an epic from a new branch to a pull request ready for you to merge |
| `refactor-audit` | Find, rank and fix quality problems without changing behaviour |
| `ci-speed` | Measure where CI's minutes go, rank the waste, and keep only the changes that measurably helped |

The planning skills serve two kinds of reader, and ask once which you
are: how familiar you are with software development terms such as epic,
commit and merge. The answer is kept as a `Reader:` line in the
project's shared instruction file. You can also set it in your personal
`~/.claude/CLAUDE.md` or Codex home `AGENTS.md`. A reader new to the terms is asked only what they can
judge: who the product is for, what it must do, and what they will live
with. Tools are recommended to them, with reasons, not offered as a
menu. A fluent reader gets the usual terms, each option's pros and cons,
and the tool choices to make. Claude uses a dialog; Codex uses one when available, otherwise it asks
the same questions in text, and each recommendation names the general rule behind it.
Each document has a status line, `draft` or `approved`, so `project-
setup` can pick up in a later session where an earlier one stopped.

## The agents

| Agent | Job | Claude, effort | Codex, effort | Edits files |
|---|---|---|---|---|
| Explore | Finds files and lines; quotes, never judges | Haiku, low | Sol, low | No |
| architect | Placement, reuse, task ownership, spec and stack options, milestone reviews | Opus, high | Astra, high | No |
| builder | Implements one scoped change against a spec section | Opus, medium | Sol, medium | Yes |
| tester | Decides what must be true and proves it with tests | Opus, medium | Sol, medium | Yes |
| debugger | Reproduces a failure, finds the root cause, makes the narrow fix | Opus, high | Sol, high | Yes |
| ui-designer | Builds screens from user goals; also reviews designs and workflows | Opus, medium | Sol, medium | Yes |
| code-reviewer | Bugs first, then simpler alternatives | Opus, medium | Sol, high | No |
| security-reviewer | Trust boundaries, access control, injection, secrets | Opus, medium | Astra, medium | No |
| a11y-reviewer | Keyboard, screen reader, contrast, phone use ("a11y" is short for accessibility) | Opus, medium | Sol, high | No |
| devops-reviewer | Build, CI, config, containers, migrations, rollback | Opus, medium | Sol, high | No |
| merger | Lands a list of task pull requests; escalates real failures | Sonnet, low | Sol, low | No |

The four agents that edit files have a Stop hook that runs `make
verify-fast` (or `make verify` when there is none) and will not let them
finish while it fails ([docs/HOOKS.md](HOOKS.md)). When a failing test
is itself the finding, because the code is wrong, the agent marks the
test as expected to fail and reports it. The check then passes, and the
task that fixes the code removes the mark.

## What the agents expect from a project

The agents are written for any web application. They learn about your
product from files in your repository, so those files must exist:

| The agents read | For |
|---|---|
| `CLAUDE.md`, "Project rules" | This project's own process rules and the few rules the product never bends |
| `docs/VISION.md` | Intent, principles, constraints, non-goals |
| `docs/SPEC.md` | Requirements. It needs a security section that lists the trust boundaries, an accessibility and design section, and an epic list |
| `docs/STACK.md` | Technology choices and the `make` targets |
| `docs/WORKFLOW.md` | Branches, checks, pull requests. Keep its section headings; agents cite them |
| `docs/REVIEW.md` | What is particular to this product that its testers, reviewers and designers look for, one section per role: invariants to test, the order defects rank in, trust zones and threat assumptions, accessibility and design checks, and the choices that are hard to undo. Keep its section headings; agents cite them |
| `docs/adr/` | Decision records: one short file per choice a reader will ask "why" of |
| `make verify` | The full local checks. The one command every agent and hook agrees on. An optional `make verify-fast` runs only the quick ones, for the Stop hook |

`scripts/sync.sh` gives a new project a starter `docs/WORKFLOW.md`,
`docs/REVIEW.md` and decision record template, and the team's process rules in
`.claude/team/RULES.md`. The `project-setup` skill writes the project's
`CLAUDE.md`: a short file of pointers, process rules and the rules the
product never bends, which points to the team's rules instead of copying
them. You then write the vision, spec and stack with Claude.

## Changing the model an agent uses

The table above is the default. Opus at medium effort does clearly
better than Sonnet at high effort for under twice the cost, and Opus at
low effort does worse than either. To save cost for one project without
editing a shared file, add a line to that project's `CLAUDE.md` under
"Project rules", for example:

> Spawn builder, tester and ui-designer on Sonnet at high effort.

The orchestrator passes the model when it starts the agent, and that
wins over the agent file. Keep the reviewers and architect on Opus: a
weak review looks the same as a clean one.

## What belongs here and what belongs in a project

- **Here:** an agent whose job is the same in every web application, and
  that can be written without naming a product, a framework or a host.
- **In the project:** anything that depends on one product's domain, its
  infrastructure or its rules. Put it in that project's `.claude/` under
  a name the shared team does not use. `sync.sh` never deletes a file.
- **No manager agent.** The main session is the orchestrator. A second
  coordinator between you and the work only adds a layer.
- **Fewer agents is better.** Each one is a prompt someone must keep
  correct. Add one when a job keeps coming up that no agent covers, not
  because a role sounds useful.
