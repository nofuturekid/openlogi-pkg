#!/usr/bin/env bash
# Fold the staged changes in the upstream clone into an applied patch.
#
#   ci/port/fixup.sh <upstream commit> <upstream-clone> <commit>
#
# For changes found after `git am` finished: stage them, then name the
# commit (patch) they belong to. Runs `git commit --fixup` and an
# autosquash rebase onto <upstream commit>; runs no other program.
set -euo pipefail
# Never create symlinks in the work tree, whatever a tree or patch says.
git() { command git -c core.symlinks=false "$@"; }

rev=$1
up=$2
commit=$3
cd "$up"
git rev-parse --verify -q "$commit^{commit}" >/dev/null
git merge-base --is-ancestor "$rev" "$commit"
git commit -q --fixup="$commit"
GIT_SEQUENCE_EDITOR=true git rebase -q -i --autosquash "$rev"
git log --oneline "$rev..HEAD"
