# CLAUDE.md

Guidance for Claude Code in this repository. <One or two sentences: what
the product is and who uses it.>

Keep this file under 150 lines. A line belongs here only if it is a
process rule, a pointer to where something is, or a rule the product
never bends. Status, architecture, requirements and what the code does
belong under `docs/`, cited by file and section.

## Where the project stands

Each step needs the user's approval before the next begins: the vision
(`docs/VISION.md`), the spec (`docs/SPEC.md`), the stack
(`docs/STACK.md`), then code, one epic at a time. The `project-setup`
skill runs the first three. Delete this section once the code exists.

## Where things are documented

- `docs/VISION.md`: product intent. Wins on questions of intent.
- `docs/SPEC.md`: requirements. Wins on what the product does.
- `docs/STACK.md`: technology choices, rejected options, `make` targets.
  Wins on how it is built.
- `docs/STATUS.md`: what each epic delivered and the gaps it left.
- `docs/WORKFLOW.md`: branching, epic plans, code style, commits, pull
  requests, checks, and secret scanning.
- `docs/adr/`: decision records, one for any choice a reader asks "why"
  of. Copy `docs/adr/0000-template.md`.
- GitHub issues (labels `enhancement` and `bug`): wanted work that is not
  yet an epic or task. File one when the user defers something.

Before implementing any subsystem, read the SPEC.md and STACK.md sections
that cover it. Cite sections by number in prompts, commits and reports.

## How work gets done here

The main session is an orchestrator: understand the request, write good
prompts, spawn agents, verify their claims, and report in plain English.
It does the work itself only for a one-line lookup or edit, for
drafting the vision, spec and stack with the user, and for writing epic
plans and pull request bodies. Agents live in
`.claude/agents/`:

| Agent | Use for |
|---|---|
| Explore | Finding where things are, on the smallest model. Run it first and feed its paths to other agents. |
| architect | Read-only design before a feature epic's plan, spec and stack options, and the review at each milestone gate. |
| builder | Implementing a scoped change against a named SPEC.md section. |
| tester | Designing tests that pin SPEC.md invariants, then running them. |
| debugger | Finding the root cause of a failure and making the narrow fix. Time-box it. |
| ui-designer | Building or polishing UI: semantic markup, phone first, fewest clicks. Review-only on request. |
| code-reviewer | Read-only review for correctness, then simplicity. |
| security-reviewer | Read-only review against the SPEC.md trust boundaries. |
| a11y-reviewer | Read-only accessibility review of UI changes. |
| devops-reviewer | Read-only review of build, CI, config, containers and migrations. |
| merger | Landing a list of task pull requests into an epic branch. Cheap. |

An epic follows the `epic-run` skill, a code quality audit
`refactor-audit`, slow CI `ci-speed`, and a new feature starts in `spec`.

Orchestration rules:

- Put each decision the user must make in AskUserQuestion, never in a
  block of text: a reasoned recommendation first, then the alternatives
  with what each gains and costs.
- Find before you delegate. When a task's files are not already known,
  run Explore and put its paths in the prompt.
- Delegate to the cheapest agent that can do the job. Use Haiku only for
  search and mechanical work, where the prompt decides every result.
  Otherwise use the model and effort in the agent's file.
- Run independent agents in parallel. Never let two agents edit the same
  files; split by module or directory and merge in the main session.
- A good prompt names the SPEC.md and STACK.md sections, the files in
  scope, the base commit, what done looks like, and what to leave alone.
- Verify before relaying: run the merge check (WORKFLOW.md, "Checks") on
  an agent's work.
- When agents disagree, read the spec section in dispute and rule. If the
  spec does not settle it, bring both positions and a recommendation to
  the user.
- An agent runs at the effort its file sets. Raise it for one task that
  needs sustained reasoning; never lower a reviewer's.
- Never `git add -A`; stage paths explicitly.

## Keeping your place

- If `HANDOFF.md` exists at the repository root, read it before anything
  else. It holds the resume point of unfinished work. Git ignores it.
- During long work, keep it current: a `Branch: <name>` line first, then
  a "Resume point" (in progress, decided and why, left to do, exact next
  step) and a "Log" of dated lines. Delete it when the work is merged.
- Update it in the same batch of tool calls as other work, never as a
  step by itself: a tool call made alone costs a full re-read of the
  conversation.
- Memory is for facts that stay true after the work is done, never task
  status.

## Testing rules

- `make verify` is the contract for the fast checks (typecheck, lint,
  unit tests, whatever the stack has). The first epic creates it; until
  then the Stop hook skips.
- Tests are part of done. Logic ships with unit tests; a change a user
  can see ships with end-to-end tests too. Design tests from the SPEC.md
  invariant, not from what the code happens to do.
- A bug fix starts with a failing test that reproduces it.
- Never lower a coverage floor or weaken a test to make a run pass; say
  so and let the user decide.

## Review and merge rules

- `main` changes only by pull request, and merging it is the user's
  decision. Prepare the pull request (WORKFLOW.md, "Pull requests"),
  then report and stop.
- The merge check run locally is the merge gate, plus the continuous
  integration checks where the project has them (WORKFLOW.md, "Checks").

## Project rules

The agents treat these as rules they may not bend. Keep the list short
and specific to this product. Replace the examples.

- Pin exact dependency versions and commit the lockfile.
- Never log, display or return a secret.
- <A rule about the data this product must never lose or expose.>
- Don't design or build the vision's non-goals.
