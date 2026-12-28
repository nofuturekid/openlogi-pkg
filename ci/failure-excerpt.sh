#!/bin/bash
# Turns a failed log into a short Markdown excerpt for the auto-port: ci/failure-excerpt.sh <log>
# The first line names the stage, from the last marker in the log. build.yml starts the
# auto-port for the stages "patch", "compile" and "tests", which a patch can cause.
set -euo pipefail
log=$1
[ -s "$log" ] || { echo "Stage: before the container started"; exit 0; }
marker=$(grep -oE '==> (Starting (prepare\(\)|build\(\)|package\(\)|tests)|Finished making|Smoke test)' "$log" | tail -n 1 || true)
case $marker in
*'prepare()')
	stage='preparing the sources (network, cargo fetch)'
	if grep -qE "hunks? FAILED|can't find file to patch|malformed patch|Reversed .* patch detected" "$log"; then
		stage='patch does not apply'
	fi
	;;
*'build()') stage='compile error' ;;
*tests) stage='tests (compile error or failed test)' ;;
*'package()' | *'Finished making') stage='packaging' ;;
*'Smoke test') stage='smoke test' ;;
*) stage='container setup (pacman, dependencies, sources)' ;;
esac
# Fenced with more tildes than any line of the text starts with, so nothing closes it early.
block() {
	local n fence
	n=$(sed -nE 's/^ {0,3}(~+).*/\1/p' <<<"$1" | awk '{ if (length > m) m = length } END { print m + 0 }')
	printf -v fence '%*s' $((n > 5 ? n + 1 : 6)) ''
	fence=${fence// /\~}
	printf '%s\n%s\n%s\n' "$fence" "$1" "$fence"
}
errors=$(grep -E -A6 '^error|FAILED|panicked at|==> ERROR' "$log" | tail -n 150 | cut -c1-300 || true)
echo "Stage: $stage"
printf '\nError lines (last 150):\n\n'
block "$errors"
printf '\nLast 60 log lines:\n\n'
block "$(tail -n 60 "$log" | cut -c1-300)"
