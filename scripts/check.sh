#!/usr/bin/env bash
# The fast checks for this repository, run by `make verify`: every agent
# and skill has the frontmatter Claude Code needs, the settings file is
# valid JSON that points at hooks that exist, and the shell scripts parse.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
bad() { echo "check: $*" >&2; fail=1; }

for file in .claude/agents/*.md .claude/skills/*/SKILL.md .claude/output-styles/*.md; do
  [ "$(head -n 1 "$file")" = "---" ] || { bad "$file has no frontmatter"; continue; }
  front="$(awk 'NR>1 && /^---$/ {exit} NR>1' "$file")"
  for key in name description; do
    grep -q "^$key:" <<<"$front" || bad "$file has no '$key:' line"
  done
done

for file in .claude/agents/*.md; do
  front="$(awk 'NR>1 && /^---$/ {exit} NR>1' "$file")"
  grep -q "^name: $(basename "$file" .md)\$" <<<"$front" || bad "$file: name does not match the file name"
  grep -Eq '^model: (opus|sonnet|haiku)$' <<<"$front" || bad "$file: model must be opus, sonnet or haiku"
done

jq empty .claude/settings.json || bad ".claude/settings.json is not valid JSON"
while IFS= read -r file; do
  [ -x "$file" ] || bad "$file is named by a hook but is missing or not executable"
done < <(grep -rhoE '\.claude/hooks/[a-z-]+\.sh' .claude/settings.json .claude/agents | sort -u)

githooks=(templates/.githooks/pre-commit templates/.githooks/commit-msg)
for file in .claude/hooks/*.sh .codex/hooks/*.sh .codex/start scripts/*.sh "${githooks[@]}"; do
  bash -n "$file" || bad "$file does not parse"
done
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x .claude/hooks/*.sh .codex/hooks/*.sh .codex/start scripts/*.sh "${githooks[@]}" || fail=1
else
  echo "check: shellcheck is not installed; skipped" >&2
fi

exit "$fail"
