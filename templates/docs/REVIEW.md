# What reviews and tests look for

This file holds what is particular to this product that its testers,
reviewers and designers should look for. The spec says what must be
true; this file says where to look and what matters most. Do not
restate a requirement here: cite its number. A rule the product never
bends goes in "Project rules" in the project instruction file, which
every agent reads; this file is for the longer material behind such
rules.

Fill in each part marked with angle brackets, or delete the brackets
and write "Nothing particular to this product." Delete this paragraph
once every part is settled. An agent ignores a part still in angle
brackets. Each agent reads its own section and cites it by name, so
keep the headings.

## Tests

`<The invariants a tester should try to break here, beyond the ones
any web application has: what must hold whatever a user does, the
states that are easy to get wrong, the data that must never be lost or
mixed up. Cite the SPEC.md requirement each one protects.>`

## Code review

`<The order this project ranks defects in, most serious first, and the
mistakes that are easy to make in this code base: a contract two parts
must agree on, a path that must stay fast, a helper that must be
used.>`

## Security review

`<The trust zones: which parts of the system trust which, and where
data crosses from one to another. The threat assumptions: who the
attacker is taken to be, what they can already reach, and what is out
of scope. SPEC.md, "Trust boundaries", lists what is checked at each
boundary; do not repeat it.>`

## Accessibility review

`<The checks particular to this product: its hardest controls, the
flows that must work by keyboard and screen reader end to end, any
target stricter than the spec's, and content the product shows but does
not draw.>`

## Design review

`<The design checks particular to this product: the screens and
components that set the pattern, the click budgets for the commonest
tasks, and the mistakes earlier designs made.>`

## Deploy review

`<What a reviewer of builds, migrations and deploys should look for
here: data that must survive every migration, the order things deploy
in, what an existing install depends on.>`

## Choices that are hard to undo

`<The choices in this product that existing installs or saved data
depend on, beyond the usual ones (a schema, a file format, a public
API, a URL scheme, a sign-in model). The architect designs these for
the long term instead of for the smallest change.>`
