#!/usr/bin/env bash
# Copies the shared team (agents, skills, hooks, output styles, team
# rules) from this repository into another project, and adds starter
# files the project does not have yet. See docs/ADOPTING.md.
#
#   scripts/sync.sh <path to the project>
#
# Shared files are replaced with the copy from here. Starter files
# (.claude/settings.json, docs/WORKFLOW.md, the decision record
# template, the git hooks) are written only when missing, because
# they belong to the project once it has them.
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -eq 1 ] || { echo "usage: scripts/sync.sh <path to the project>" >&2; exit 2; }
target="$(cd "$1" 2>/dev/null && pwd)" || { echo "sync: $1 is not a folder" >&2; exit 2; }

[ "$target" != "$here" ] || { echo "sync: the target is this repository" >&2; exit 2; }
git -C "$target" rev-parse --show-toplevel >/dev/null 2>&1 ||
  { echo "sync: $target is not a git repository; run 'git init' there first" >&2; exit 2; }

shared=(.claude/agents .claude/skills .claude/hooks .claude/output-styles .claude/team)

# Every shared file, as a path from the root of either repository.
files=()
for dir in "${shared[@]}"; do
  while IFS= read -r -d '' file; do
    files+=("${file#"$here"/}")
  done < <(find "$here/$dir" -type f -print0 | sort -z)
done

# A project's copy with uncommitted changes would be lost for good, so
# stop and let the owner commit or discard them first. A file the project
# added under a name of its own is never replaced, so it is not checked.
dirty="$(git -C "$target" status --porcelain -- "${files[@]}")"
if [ -n "$dirty" ]; then
  {
    echo "sync: $target has uncommitted changes in files this script replaces:"
    echo "$dirty"
    echo "Commit or discard them, then run this again."
  } >&2
  exit 1
fi

# put <source> <destination> <replace|keep>
put() {
  local src="$1" dst="$2" mode="$3"
  if [ ! -e "$dst" ]; then
    mkdir -p "$(dirname "$dst")"
    cp -p "$src" "$dst"
    echo "  new      ${dst#"$target"/}"
  elif cmp -s "$src" "$dst"; then
    :
  elif [ "$mode" = replace ]; then
    cp -p "$src" "$dst"
    echo "  updated  ${dst#"$target"/}"
  else
    echo "  kept     ${dst#"$target"/} (the project's own; compare it with ${src#"$here"/})"
  fi
}

echo "Shared files:"
for file in "${files[@]}"; do
  put "$here/$file" "$target/$file" replace
done

echo "Starter files:"
put "$here/.claude/settings.json" "$target/.claude/settings.json" keep
while IFS= read -r -d '' file; do
  put "$file" "$target/${file#"$here"/templates/}" keep
done < <(find "$here/templates" -type f -print0 | sort -z)

# Local files that are never shared: Claude Code's own two, and the
# handoff file that holds the resume point of unfinished work.
for line in ".claude/settings.local.json" ".claude/worktrees/" "/HANDOFF.md"; do
  if ! grep -qxF "$line" "$target/.gitignore" 2>/dev/null; then
    echo "$line" >>"$target/.gitignore"
    echo "  added    $line to .gitignore"
  fi
done

# Record which version of the team the project now has.
version="$(git -C "$here" describe --always --dirty 2>/dev/null || echo unknown)"
echo "$version" >"$target/.claude/team-version"

echo
echo "Synced team version $version into $target."
echo "Review the changes there with 'git status' and 'git diff', then commit them."
