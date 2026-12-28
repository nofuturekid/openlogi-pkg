#!/bin/bash
# Prepares the independent reviewer's material. Uses git only; runs no upstream or port code.
#
#   ci/auto-port/review-context.sh <prev commit> <commit> <old package dir> <new package dir> <out>
#
# <old package dir> is main (the series built on <prev commit>), <new package dir> the port's
# head (the series ported to <commit>). Writes:
#   <out>/upstream               AprilNEA/OpenLogi with history; branch old = the old
#                                series on <prev commit>, branch new = the new series on <commit>
#   <out>/patched                worktree of new: the code that would ship
#   <out>/range-diff.txt         old series vs new series
#   <out>/series.txt             each patch: kept, rewritten or dropped
#   <out>/upstream.stat          what upstream changed from <prev commit> to <commit>
#   <out>/upstream-touched.diff  those changes, limited to the files the series touches
set -euo pipefail

prev=$1 rev=$2
old=$(realpath "$3")
new=$(realpath "$4")
out=$(realpath -m "$5")
here=$(dirname "$(realpath "$0")")
for t in "$prev" "$rev"; do
	[[ $t =~ ^[0-9a-f]{40}$ ]] || {
		echo "bad commit id: $t" >&2
		exit 1
	}
done

mkdir -p "$out"
up="$out/upstream"
git clone -q -c core.symlinks=false https://github.com/AprilNEA/OpenLogi.git "$up"
git -C "$up" config advice.detachedHead false

bash "$here/../port/rebase-series.sh" "$prev" "$up" "$old"
git -C "$up" branch -q -M "port/$prev" old
bash "$here/../port/rebase-series.sh" "$rev" "$up" "$new"
git -C "$up" branch -q -M "port/$rev" new
git -C "$up" worktree add -q --detach "$out/patched" new

git -C "$up" range-diff --no-color "$prev..old" "$rev..new" >"$out/range-diff.txt"
git -C "$up" diff --stat "$prev" "$rev" >"$out/upstream.stat"
mapfile -t touched < <(git -C "$up" diff --name-only "$prev" old; git -C "$up" diff --name-only "$rev" new)
mapfile -t touched < <(printf '%s\n' "${touched[@]}" | sort -u)
git -C "$up" diff "$prev" "$rev" -- "${touched[@]}" >"$out/upstream-touched.diff"
{
	while read -r name; do
		if [ ! -f "$new/$name" ]; then
			echo "dropped:   $name"
		elif cmp -s "$old/$name" "$new/$name"; then
			echo "unchanged: $name"
		else
			echo "rewritten: $name"
		fi
	done < <(bash "$here/../port/series.sh" "$old")
} >"$out/series.txt"
cat "$out/series.txt"
