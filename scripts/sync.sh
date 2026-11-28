#!/usr/bin/env bash
# Install or update the selected providers in a Git checkout. See docs/ADOPTING.md.
set -euo pipefail
die() { echo "sync: $*" >&2; exit 1; }
usage() { echo 'usage: scripts/sync.sh [--provider claude|codex|both] [--replace-existing] <project>' >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd -P)
provider=""
replace=false
while [[ $# -gt 1 ]]; do
  case "$1" in
    --provider) [[ $# -ge 3 ]] || usage; provider=$2; shift 2 ;;
    --replace-existing) replace=true; shift ;;
    *) usage ;;
  esac
done
[[ $# == 1 ]] || usage
case "$provider" in ""|both|claude|codex) ;; *) usage ;; esac
cd -- "$1" || die "target must already exist"
root=$(pwd -P)
[[ "$root" != "$here" && "$root" == "$(git rev-parse --show-toplevel)" ]] ||
  die "choose the root of a different Git repository"

# A per-worktree lock serializes mode selection as well as publication.
lock=$(git rev-parse --git-path team-sync.lock)
mkdir "$lock" || die "another sync holds $lock"
stage=""
applied=0
published=()
cleanup() {
  local i rel
  if [[ $applied != complete ]]; then
    for ((i=applied-1; i>=0; i--)); do
      rel=${published[i]}
      if [[ -f "$stage/$i.old" ]]; then mv -f -- "$stage/$i.old" "$rel"
      else rm -f -- "$rel"; fi
    done
  fi
  if [[ -n "$stage" ]]; then rm -rf -- "$stage"; fi
  rmdir "$lock"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
stage=$(mktemp -d "$root/.team-sync.XXXXXXXX")

claude=false
codex=false
[[ -e .claude/team-version || "$provider" == claude || "$provider" == both ]] && claude=true
[[ -e .codex/team-version || "$provider" == codex || "$provider" == both ]] && codex=true
if ! "$codex"; then claude=true; fi
managed=()
starters=()
markers=()
dirs=()
if "$claude"; then
  dirs+=(.claude/agents .claude/skills .claude/hooks .claude/team .claude/output-styles)
  starters+=(.claude/settings.json)
  markers+=(.claude/team-version)
fi
if "$codex"; then
  dirs+=(.codex/agents .agents/skills .codex/hooks .codex/team)
  managed+=(.codex/start .codex/run-role)
  starters+=(.codex/config.toml .codex/hooks.json .codex/rules/team.rules)
  markers+=(.codex/team-version)
fi
for dir in "${dirs[@]}"; do
  while IFS= read -r -d '' file; do managed+=("${file#"$here/"}"); done < <(find "$here/$dir" -type f -print0 | sort -z)
done
while IFS= read -r -d '' file; do starters+=("${file#"$here/templates/"}"); done < <(find "$here/templates" -type f -print0 | sort -z)

# Check every destination before publishing any changes.
paths=("${managed[@]}" "${starters[@]}" "${markers[@]}" .gitignore)
if "$codex"; then paths+=(AGENTS.md); if "$claude"; then paths+=(CLAUDE.md); fi; fi
for rel in "${paths[@]}"; do
  [[ ! -L "$rel" && ( ! -e "$rel" || -f "$rel" ) ]] || die "expected a regular file at $rel"
  dir=$(dirname "$rel")
  while [[ "$dir" != . ]]; do
    [[ ! -L "$dir" && ( ! -e "$dir" || -d "$dir" ) ]] || die "unsafe or obstructed destination $dir"
    dir=$(dirname "$dir")
  done
done
dirty=$(git status --porcelain --untracked-files=all -- "${managed[@]}" "${markers[@]}")
[[ -z "$dirty" ]] || die "commit or discard changes to managed files before syncing:
$dirty"

# Report a starter the project owns, with what the team's copy gained
# since the version this project last synced, when that commit is known.
kept() {
  local src=${1#"$here/"} rel=$2 old="" marker changes
  for marker in .claude/team-version .codex/team-version; do
    if [[ -z "$old" && -f "$marker" ]]; then old=$(head -n 1 "$marker"); fi
  done
  old=${old%-dirty}
  if [[ "$1" != "$here/"* || -z "$old" ]] ||
      ! git -C "$here" rev-parse -q --verify "$old^{commit}" >/dev/null 2>&1; then
    echo "  kept     $rel (project-owned; compare with $src)"
    return
  fi
  changes=$(git -C "$here" diff --no-color "$old" -- "$src")
  if [[ -z "$changes" ]]; then
    echo "  kept     $rel (project-owned; the starter has not changed since $old)"
    return
  fi
  echo "  kept     $rel (project-owned; the starter $src changed since $old:)"
  printf '%s\n' "           ${changes//$'\n'/$'\n'           }"
}

# Stage independent files on this filesystem, then publish with atomic renames.
queue() {
  local src=$1 rel=$2 mode=$3 i=${#published[@]}
  if [[ -f "$rel" ]]; then
    if cmp -s "$src" "$rel" && [[ ( -x "$src" && -x "$rel" ) || ( ! -x "$src" && ! -x "$rel" ) ]]; then return; fi
    if [[ "$mode" == keep ]]; then
      kept "$src" "$rel"
      return
    fi
    cp -p -- "$rel" "$stage/$i.old"
  fi
  cp -p -- "$src" "$stage/$i.new"
  published+=("$rel")
}
for rel in "${managed[@]}"; do
  if [[ -f "$rel" ]]; then
    git check-ignore -q -- "$rel" && die "refusing to replace ignored file $rel"
    marker=.codex/team-version
    [[ "$rel" == .claude/* ]] && marker=.claude/team-version
    if [[ ! -e "$marker" ]] && ! "$replace" && ! cmp -s "$rel" "$here/$rel"; then
      die "collision at $rel: move project-specific content first, or use --replace-existing to adopt committed files"
    fi
  fi
  queue "$here/$rel" "$rel" replace
done
for rel in "${starters[@]}"; do
  src="$here/templates/$rel"
  [[ -f "$src" ]] || src="$here/$rel"
  queue "$src" "$rel" keep
done
if "$codex"; then
  if [[ ! -e AGENTS.md ]]; then
    if [[ -f CLAUDE.md && ! -L CLAUDE.md ]] && ! grep -Eq '^@(\./)?AGENTS\.md[[:space:]]*$' CLAUDE.md; then
      echo 'Read CLAUDE.md for shared project instructions. Edit CLAUDE.md for project rules, Reader: and planning status.'
    else
      printf '# Project instructions\n\nThis file owns the shared project instructions.\n'
    fi >"$stage/guide"
    if "$claude"; then
      echo 'For Claude Code use .claude/team/RULES.md.' >>"$stage/guide"
    fi
    echo 'Read HANDOFF.md first when it exists. For Codex use .codex/team/RULES.md.' >>"$stage/guide"
    queue "$stage/guide" AGENTS.md keep
  fi
  if "$claude" && [[ ! -e CLAUDE.md ]]; then
    printf '@AGENTS.md\n' >"$stage/entry"
    queue "$stage/entry" CLAUDE.md keep
  fi
fi
ignore="$stage/ignore"
if [[ -f .gitignore ]]; then cp -p .gitignore "$ignore"; else touch "$ignore"; fi
lines=()
if "$claude"; then lines+=(.claude/settings.local.json .claude/worktrees/); fi
lines+=(/HANDOFF.md)
for line in "${lines[@]}"; do
  if ! grep -qxF "$line" "$ignore"; then
    if [[ -s "$ignore" && -n "$(tail -c 1 "$ignore")" ]]; then echo >>"$ignore"; fi
    echo "$line" >>"$ignore"
  fi
done
queue "$ignore" .gitignore replace
git -C "$here" describe --always --dirty >"$stage/version"
for rel in "${markers[@]}"; do queue "$stage/version" "$rel" replace; done
for ((i=0; i<${#published[@]}; i++)); do
  rel=${published[i]}
  mkdir -p -- "$(dirname "$rel")"
  mv -f -- "$stage/$i.new" "$rel"
  applied=$((i+1))
done
applied=complete
for ((i=0; i<${#published[@]}; i++)); do
  if [[ -f "$stage/$i.old" ]]; then echo "  updated  ${published[i]}"; else echo "  new      ${published[i]}"; fi
done
echo "Synced team $(cat "$stage/version") into $root. Review the changes with git diff."
if "$codex"; then
  echo 'In Codex, trust the project and review the team hooks in /hooks.'
  if [[ -f CLAUDE.md ]]; then echo 'Check both root guides name one owner for shared instructions.'; fi
fi
