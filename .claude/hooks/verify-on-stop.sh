#!/usr/bin/env bash
# Stop hook for agents that edit code (builder, tester, debugger,
# ui-designer): refuse to finish while the fast checks fail in the agent's
# working directory. The checks are whatever `make verify-fast` runs, or
# `make verify` when the project has no `verify-fast` target. A project
# with neither target is skipped, so this is safe to install before the
# stack is chosen.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
input="$(cat)"
if command -v jq >/dev/null 2>&1; then
  cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
else
  cwd="$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("cwd",""))')"
fi
[ -n "$cwd" ] || exit 0
cd "$cwd" 2>/dev/null || exit 0

[ -f Makefile ] || exit 0
target=verify-fast
make -n "$target" >/dev/null 2>&1 || target=verify
make -n "$target" >/dev/null 2>&1 || exit 0

# Hooks do not see the PATH that use-node.sh sets for Bash calls, so find
# the .nvmrc Node again here.
# shellcheck source-path=SCRIPTDIR source=node-path.sh
. "$here/node-path.sh"
bin="$(node_bin_for "$PWD")"
[ -n "$bin" ] && export PATH="$bin:$PATH"

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
if ! make --no-print-directory "$target" >"$log" 2>&1; then
  {
    echo "make $target failed in $PWD. Fix it before you finish. Last lines:"
    tail -n 40 "$log"
  } >&2
  exit 2
fi
exit 0
