# CLAUDE.md

Guidance for Claude Code in this repository. <One or two sentences: what
the product is and who uses it.> Keep this file under 150 lines. It holds
only pointers and process rules: how work is delegated, tested, reviewed
and merged. Status, architecture and what the code does belong under
`docs/`, cited by file and section, never here.

## Where the project stands

Work proceeds in this order, and each step needs the user's approval
before the next begins. Delete this section once the code exists.

1. **Vision** (`docs/VISION.md`). Intent, principles, constraints,
   non-goals, and the questions still open.
2. **Spec** (`docs/SPEC.md`). Numbered requirements, each marked P0 (no
   first usable version without it), P1 (works without it, but not well)
   or P2 (wanted, not scheduled). It includes a security section listing
   every trust boundary, an accessibility and design section, an ordered
   epic list with what each delivers, and milestone gates.
3. **Stack** (`docs/STACK.md`). Each technology choice, why, and what was
   rejected and why. It defines the `make` targets, including
   `make verify` (see "Testing rules").
4. **Code**, one epic at a time.

The `project-setup` skill runs steps 1 to 3 in order, through the
`vision`, `spec`, `stack` and `doc-check` skills.

Open questions in the vision belong to the user: give two to four
options with gains and costs, recommend one, and record the answer in
the spec. The `spec` and `stack` skills say when to use the architect.

## Where things are documented

- `docs/VISION.md`: product intent. Wins on questions of intent.
- `docs/SPEC.md`: requirements. Wins on implementation detail.
- `docs/STACK.md`: technology choices and rejected options.
- `docs/STATUS.md`: what each epic delivered and the gaps it left,
  written by each epic's fold task.
- `docs/WORKFLOW.md`: local development, branching, epic plans, code
  style, commit messages, pull requests, checks, and secret scanning.
- `docs/adr/`: decision records, one for any choice a reader asks "why"
  of. Copy `docs/adr/0000-template.md`.
- GitHub issues (labels `enhancement` and `bug`): wanted work that is not
  yet an epic or task. File one when the user defers something.

Before implementing any subsystem, read the SPEC.md and STACK.md sections
that cover it. Cite sections by number in prompts, commits and reports.

## How work gets done here

The main session is an orchestrator: understand the request, write good
prompts, spawn agents, verify their claims, and report in plain English.
It does the work itself only for a one-line lookup or edit, or for
drafting the vision, spec and stack with the user. Agents live in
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

Running an epic (task pull requests and how they land, which reviewers
run, the fold, the epic pull request) follows the `epic-run` skill.
A code quality audit follows the `refactor-audit` skill. Slow CI
follows the `ci-speed` skill. A new feature starts in the `spec` skill.

Orchestration rules:

- Put each decision the user must make in AskUserQuestion, never as a
  question buried in a block of text. Give each a reasoned recommendation,
  listed first, and plausible alternatives with what each gains and costs.
- Find before you delegate. When the files a task touches are not
  already known, run Explore and put its paths in the prompt. An agent on
  a large model that searches for itself pays large-model prices for it.
- Delegate to the cheapest agent that can do the job. When a builder or
  tester prompt settles every choice, spawn it on Sonnet at high effort
  and tell it to stop and report any choice the prompt leaves open.
- Run independent agents in parallel. Never let two agents edit the same
  files; split by module or directory and merge in the main session.
- A good prompt names the SPEC.md and STACK.md sections, the files in
  scope, the base commit, what done looks like, and what to leave alone.
- Agent worktrees start at `main`. Tell a worktree agent the exact commit
  to reset to, and land its work with `git diff <base> <head> | git apply
  --3way`, not a rebase.
- Verify before relaying: run `make verify` on an agent's work. A Stop
  hook runs it for builder, tester, debugger and ui-designer.
- When agents disagree, read the spec section in dispute and rule. If the
  spec does not settle it, bring both positions and a recommendation to
  the user. Say what was ruled in the report.
- Default effort is low. Raise it for one task when it needs sustained
  reasoning. Time-box debugging agents.
- Never `git add -A`; stage paths explicitly.
- Delete local branches and agent worktrees after a merge.

## Keeping your place

- If `HANDOFF.md` exists at the repository root, read it before anything
  else. It holds the resume point of unfinished work. Git ignores it.
- During long work, keep it current: a `Branch: <name>` line first,
  naming the branch the work is on, then a "Resume point" section (in
  progress, decided and why, left to do, exact next step), rewritten as
  things change, and a "Log" section of dated lines below it. A hook
  uses the branch line to tell the user when the work has been merged.
- Update it in the same batch of tool calls as other work, never as a
  step by itself. A tool call made alone costs a full re-read of the
  conversation; one made beside others costs almost nothing.
- Memory is for facts that stay true after the work is done. Task status
  goes in `HANDOFF.md`, and the file is deleted when the work is merged.

## Testing rules

- `make verify` is the contract for the fast checks (typecheck, lint,
  unit tests, whatever the stack has). The stack step creates it; until
  then the Stop hook skips. Prefer a `make` target over an invented
  command.
- Tests are part of done. A change ships with unit tests for its logic,
  and any change a user can see ships with end-to-end tests too. Design
  tests from the SPEC.md invariant, not from what the code happens to do.
- Write the test first when the behavior is clear enough to state; at
  minimum, a bug fix starts with a failing test that reproduces it.
- Never lower a coverage floor or weaken a test to make a run pass; say
  so and let the user decide.

## Review and merge rules

- `main` changes only by pull request, and merging it is the user's
  decision. Prepare the pull request, citing the SPEC.md and STACK.md
  sections it serves and how it was verified (WORKFLOW.md, "Pull
  requests"), then report and stop.
- `make verify` run locally is the merge gate, plus the continuous
  integration checks where the project has them (WORKFLOW.md, "Checks").

## Project rules

The agents treat these as rules they may not bend. Keep the list short
and specific to this product. Replace the examples.

- Pin exact dependency versions and commit the lockfile.
- Never log, display or return a secret.
- <A rule about the data this product must never lose or expose.>
- Don't design or build the vision's non-goals.
