#!/usr/bin/env bash
# Run in the workflow checkout. Keep the hub's project artifact flat, even
# when the release tag predates the declaration. Never read from the tag.
set -euo pipefail

directory=$(git ls-tree HEAD -- .jaws)
[[ -z "$directory" || "$directory" == "040000 tree "* ]] || exit 1
entry=$(git ls-tree HEAD -- project.hcl jaws.hcl .jaws/project.hcl .jaws/jaws.hcl)
# Match one complete entry, including mode. Multiple entries contain a newline.
if [[ ! "$entry" =~ ^100(644|755)" blob "([0-9a-f]+)$'\t'(\.jaws/)?project\.hcl$ ]]; then
  echo 'Expected exactly one regular project.hcl in .jaws/ or the repository root.' >&2
  exit 1
fi
blob=${BASH_REMATCH[2]}
mkdir "$1"
git cat-file blob "$blob" > "$1/project.hcl"
test -s "$1/project.hcl"
