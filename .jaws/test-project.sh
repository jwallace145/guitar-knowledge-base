#!/usr/bin/env bash
# Exercise the same Git blob selection as the release job.
set -euo pipefail
stage="$PWD/.jaws/stage-project.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
bash "$stage" "$tmp/artifact"
cmp .jaws/project.hcl "$tmp/artifact/project.hcl"
test "$(ls -A "$tmp/artifact")" = project.hcl

git init -q "$tmp/repo"
cd "$tmp/repo"
commit_tree() {
  git add -A
  git -c user.name=test -c user.email=test@example.org commit -qm fixture --allow-empty
}
reject() {
  commit_tree
  dest=$(mktemp -d "$tmp/test.XXXXXXXX")/artifact
  if bash "$stage" "$dest" 2>/dev/null; then
    echo 'Accepted an unsafe or ambiguous declaration.' >&2
    exit 1
  fi
  test ! -s "$dest/project.hcl"
}
reject
printf 'legacy\n' > project.hcl
commit_tree
bash "$stage" "$tmp/legacy"
cmp project.hcl "$tmp/legacy/project.hcl"
mkdir .jaws
cp project.hcl .jaws/project.hcl
reject
mv project.hcl jaws.hcl
reject
mv jaws.hcl .jaws/jaws.hcl
reject
mv .jaws/jaws.hcl other
ln -sf ../other .jaws/project.hcl
reject
rm .jaws/project.hcl
: > .jaws/project.hcl
reject
mv .jaws real
ln -s real .jaws
cp other project.hcl
reject
