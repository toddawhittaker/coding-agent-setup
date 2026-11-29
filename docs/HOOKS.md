# Hooks and the output style

A hook is a script Claude Code runs at a fixed moment: when a session
starts, when you send a prompt, when Claude finishes a turn. Claude does
not choose to run it, so a hook is how you get behaviour that happens
every time. The scripts are in `.claude/hooks/`. Session hooks are turned
on in `.claude/settings.json`; the verify hook is turned on in the
frontmatter of each agent that uses it.

## The hooks

| Script | Runs | What it does |
|---|---|---|
| `verify-on-stop.sh` | When builder, tester, debugger or ui-designer tries to finish | Runs `make verify-fast` in the agent's folder, or `make verify` when there is no `verify-fast` target. If it fails, the agent is sent back with the last 40 lines of output. A `Makefile` that cannot be read, or a target that cannot be built, counts as a failure. Skips a project with neither target |
| `use-node.sh` | Session start | Puts the Node version named in `.nvmrc` on PATH for every command Claude runs, or the newest installed one with the same major version when that exact version is not installed. Does nothing without `.nvmrc` or nvm |
| `node-path.sh` | Never by itself | Shared helper that finds the nvm Node folder for the two scripts above |
| `idle-checkpoint.sh` | Each prompt (`disarm`) and each finished turn (`arm`) | After 50 idle minutes, wakes Claude once to write its resume point to `HANDOFF.md`, before the prompt cache expires and resuming gets slow and costly. One save per idle stretch |
| `context-alert.sh` | Each prompt | Shows you one line once the conversation passes 256,000 tokens. It tells Claude nothing; when to start a new session is your call |
| `turn-stamp.sh` | Each finished turn | Prints the date, time and context size |
| `handoff-check.sh` | Session start | Shows you one line when `HANDOFF.md` looks finished: the branch on its `Branch:` line is gone or already merged into the default branch, or, with no branch to judge, the file has not changed in seven days. It tells Claude nothing; deleting the file is your call |

### Settings you can change

Set these as environment variables, for example in the `env` block of
`.claude/settings.local.json`:

| Variable | Default | Meaning |
|---|---|---|
| `CONTEXT_ALERT_TOKENS` | `256000` | Where `context-alert.sh` starts warning |
| `CHECKPOINT_IDLE` | `3000` | Idle seconds before `idle-checkpoint.sh` wakes Claude. Keep it under 3500, the hook's timeout in `settings.json`, or it never fires |
| `CHECKPOINT_STATE` | `~/.claude/hooks/state` | Where the checkpoint keeps its small state files |
| `HANDOFF_STALE_DAYS` | `7` | Days unchanged before `handoff-check.sh` calls a handoff with no branch to judge out of date |

### A hook that talks to Claude changes what Claude does

A hook can show a line to you, or add text to what Claude reads. Text
Claude reads on every prompt acts like an instruction repeated on every
prompt, whatever it says. So a hook that only informs should speak to
the user, and a hook that instructs should fire once and ask for one
action.

### What they need

- `jq` for every session hook except `use-node.sh`, and `git` for
  `handoff-check.sh`.
  `verify-on-stop.sh` falls back to Python when `jq` is missing.
- `make` for `verify-on-stop.sh`.
- They are written for Linux, including Windows Subsystem for Linux. On
  macOS, `turn-stamp.sh` and `context-alert.sh` need `tac` from GNU
  coreutils (`brew install coreutils`) to read the context size; without
  it the time still prints and the alert stays silent.

### One copy runs, not two

The session hooks, all but `use-node.sh`, can also be installed for
every project at once by copying them to `~/.claude/hooks/` and adding
their entries to `~/.claude/settings.json`, with each command changed
to start `"$HOME"/.claude/hooks/` in place of
`"$CLAUDE_PROJECT_DIR"/.claude/hooks/`. When a script of the same name
exists there, the project copy exits at once, so nothing fires twice.

### Turning a hook off

Delete its entry from the project's `.claude/settings.json`. That file
belongs to the project, so `sync.sh` will not put the entry back. To turn
off the verify hook for one agent, tell the orchestrator not to use that
agent; do not edit the shared agent file, because the next sync replaces
it.

## The git hooks

These are git hooks, not Claude Code hooks: git runs them when you
commit. Enable them once per clone with
`git config core.hooksPath .githooks`. Unlike the session hooks, they
refuse when they cannot check: `pre-commit` refuses every commit while
gitleaks is not installed.

| Hook | What it does |
|---|---|
| `pre-commit` | Runs gitleaks on staged changes and refuses a commit that contains something shaped like a password or key |
| `commit-msg` | Refuses a commit message that credits an AI assistant with a co-author or "generated with" line. Its pattern is in `ai-credit.pattern` beside it, so a CI check of pull request titles and bodies can read the same one |

The pattern matches a tool's name only as a whole word, so "Claudette"
and "cursor-based pagination" pass. It also passes a "generated with"
line that starts with a quote mark or a backtick, so a message can
quote the line it is talking about. One limit is known: a real person
whose name holds a tool's name as a whole word, such as "Ann Cursor",
is refused as a co-author.

The starter `.claude/settings.json` also sets `attribution` to empty, so
Claude Code does not add such a line itself. The hook is there for the
message an agent writes by hand.

## The output style

An output style changes how Claude writes to you. One is included,
`plain-english`, in `.claude/output-styles/`. It is written for a smart
reader who is new to software engineering:

- It leads with the answer, uses everyday words, and explains a technical
  term the first time it appears.
- It gives the reason along with the fact, at a length that fits the
  need.
- When you have to decide something, it gives the real options with what
  each gains and costs, and recommends one. Questions Claude asks you
  through a dialog follow the same rules and can be read by themselves.

When the project's or your own instruction file says `Reader: fluent in
software development terms.`, the style uses the usual terms without
defining them and keeps its other rules.

It is not on by default. Turn it on with `/config`, under "Output
style", or for everyone who works in a project by adding
`"outputStyle": "plain-english"` to that project's
`.claude/settings.json`.

## Codex CLI

Codex loads `.codex/hooks.json` from a trusted project. Run `/hooks`,
review the command definitions and trust the ones you want. After a
definition changes it needs review again. An existing hooks file belongs
to the project; compare a kept starter with the version here. Disable
individual hooks in the CLI or edit that starter. Codex hooks and
Claude hooks have separate registrations and state.

| Behavior | How it runs in Codex |
|---|---|
| Editing role verification | Synchronous `SubagentStop` matches builder, tester, debugger and ui-designer. A writer started by `.codex/run-role` uses a scoped `Stop` hook and the launcher also checks its final result. Both run the same `make verify-fast` or `make verify` helper Claude uses. Failure returns the tail of the log. |
| Node | Start Codex with `.codex/start`. It resolves the project's nvm version, sets the shell tool's PATH, and uses non-login shells so a profile cannot replace that PATH. Role sessions and the make hook use the same resolver. Running plain `codex` uses your ordinary shell environment. |
| Stale handoff | At startup or resume, display the shared Git branch/age check as a user-visible message. `HANDOFF_STALE_DAYS` works on both providers. |
| Turn stamp and context alert | Save the latest completed main model request's token usage for that session. Show the time at Stop and the count when available. At prompt submission, warn above `CONTEXT_ALERT_TOKENS`. Compaction and session end clear the count. State lives under `$XDG_STATE_HOME/codex-team/usage` or `~/.local/state/codex-team/usage`. |
| Idle save | Claude keeps its 50-minute timer. Codex background hooks cannot start a turn while idle. The Codex team rules call for an active checkpoint at approvals, verification boundaries and provider switches. |

The two Git hooks run through Git for either provider. Enable them once
per clone after installing gitleaks. To opt into the Codex plain-English
style, add “In Codex, follow .codex/team/plain-english.md for user-facing
replies” to your project instructions. The prose comes from the same
source as Claude's selectable output style.

See the [Codex hook reference](https://developers.openai.com/codex/hooks)
for event fields, return codes, hook trust and background execution.
