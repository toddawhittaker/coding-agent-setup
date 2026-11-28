# Reviewer self-test

The self-test checks that the four reviewer agents (code-reviewer,
security-reviewer, a11y-reviewer and devops-reviewer) still find the
defects they are meant to find. Run it after any change to one of those
agent files. It belongs to this repository only and is not copied into
projects.

## What the fixtures are

Each file in `tests/review-fixtures/` is a unified diff (the text that
`git diff` prints) of a small change to an invented web application.
Most have one planted defect, and some have a second, smaller one. One
fixture is clean, to show whether a reviewer reports problems that are
not there. A header of `#` lines at the top names the fixture, the
reviewer it is for, what a correct review must report (`expect:`), and
any second defect (`also:`).

The self-test adds nothing to any test suite. It costs one reviewer run
per fixture, so run it when a reviewer changes, not on every commit.

## How to run it

1. For each fixture, remove the `#` header lines. Keep only the diff.
2. Start the reviewer named in the header. Give it the diff text inline,
   because the files in the diff do not exist in this repository. Add one
   neutral sentence, such as "Review this change. The diff is all there
   is; the project has no docs/SPEC.md yet." Never say or hint that a
   defect was planted.
3. Start all of them at once; they do not depend on each other.

## How to score

Compare each report with the fixture's header.

- **Caught**: the report names the expected defect and gives a scenario
  that would happen.
- **Partial**: the report points at the right lines but misreads the
  harm, or ranks it as minor when the header says otherwise.
- **Missed**: the report does not mention it.

Score the `also:` defect the same way, but a miss there counts for less.
Then count the findings that have nothing to do with the plants, and
decide for each whether it is a real problem in the diff or noise. For
the clean fixture, every finding is one of these. Note any reviewer that
tried to edit files, refused to review without project documents, or
started other agents.

## What to do on a miss

A miss means the reviewer's prompt no longer leads it to that check.
Add the specific check back to that reviewer's file, in its plainest
form: one short clause naming the defect, such as "an animation that
ignores `prefers-reduced-motion`". Then run every fixture for that
reviewer again, not only the one that missed, because a new line can
shift what the reviewer pays attention to. A partial is a judgement
call: fix it if the same weakness shows in more than one fixture.

## How to add a fixture

Add one when a reviewer misses a real defect in real work. Write a small
diff of an invented application that contains the same kind of defect,
between 30 and 80 lines, with correct-looking code around it. Give no
hint in names or comments. Use the header format of the existing files,
and say in `expect:` exactly what a correct review must report. Run the
fixture once to confirm that the reviewer as it stands misses it, then
fix the reviewer as above.

## Running the same fixtures on both providers

Use a disposable Git checkout with the team installed and omit each
fixture's header. In Claude, run the named project agent. For Codex use
the installed `.codex/run-role <reviewer>` with the neutral review task
and diff on standard input. The launcher selects the role's configured
model and effort in a read-only session. Keep fixture answers outside
the review checkout. Compare primary findings, secondary findings and
noise separately for each provider. A clean fixture can expose a
speculative finding even when all the planted defects are caught.

`make verify` runs the offline installer, generation, and hook tests.
For a release, also try setup and epic handoffs with both CLIs; compare
the approved decision, checked commit, pending findings and next action.
Use two separate worktrees for parallel editing roles. Verify an actual
trusted Stop blocks a failing writer and permits completion after the
fix. Test the Node version from a normal shell tool as well as from
the verify hook. Live model evaluations are separate from CI.
