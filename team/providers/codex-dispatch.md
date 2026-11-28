## Dispatch in Codex

Use the named role when the client exposes it and can bind it to the
assigned checkout. A child normally inherits the parent’s workspace and
permissions. For read-only roles in a writable session, pipe the scoped
task to `.codex/run-role <role>` in the review checkout. It starts a fresh
read-only Codex CLI session with the role's actual prompt, model and effort.
For an inspection-only UI task use its read-only role mode.
Use the same runner when the client cannot select a named custom agent.
For parallel writers, create each task branch and linked worktree at the
approved commit first. In that checkout, use its own `.codex/run-role
builder --branch <task-branch> --base <commit>` (or the assigned editing
role). Read its exit status and verification output; return failures to
the writer. Give each task a separate temporary scratch directory. Keep
the parent available while commands run. Use this session’s result and
job handles to wait or follow up; persist decisions in HANDOFF.md.
Start debugging on the configured Sol high profile. If evidence from a
focused attempt leaves the cause unresolved and further attempts repeat
the same checks, hand the observations, ruled-out causes and failing
check to debugger on GPT-6.2 Astra at high effort. For the CLI runner,
pass `--model gpt-6.2-astra --effort high` and the current verified HEAD
of the assigned task branch. Respect explicit project or user overrides.
If nested dispatch is unavailable, send broad lookups to the parent.
Ask in text and wait whenever a skill calls for a dialog the client lacks.
