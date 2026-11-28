#!/usr/bin/env bash
# A role launched as a standalone session uses Stop instead of SubagentStop.
case "${CODEX_TEAM_WRITER:-}" in
  builder|debugger|tester|ui-designer) exec "$(dirname "$0")/verify-on-stop.sh" ;;
esac
