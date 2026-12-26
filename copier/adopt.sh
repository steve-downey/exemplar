#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#
# Put an existing library under the copier template.
#
#   copier/adopt.sh <project-directory> [copier copy options...]
#
# Infrastructure files are replaced by the template's. Files that belong to the
# project are kept where they already exist, no skeleton sources are added, and
# nothing is committed: review the result with 'git diff' before committing.

set -euo pipefail

TEMPLATE=${TEMPLATE:-https://github.com/steve-downey/exemplar.git}
TEMPLATE_REF=${TEMPLATE_REF:-copier-extended}

project=${1:?usage: adopt.sh <project-directory> [copier copy options...]}
shift
cd "$project"

if [[ -n "$(git status --porcelain)" ]]; then
    echo "adopt.sh: $project has uncommitted changes; commit them first." >&2
    exit 1
fi

# Kept as they are when the project already has them.
keep=(
    README.md CONTRIBUTING.md LICENSE CMakeLists.txt lockfile.json
    vcpkg.json vcpkg-configuration.json .beman-tidy.yaml .github/CODEOWNERS
    'include/**' 'src/**' 'examples/**' 'tests/**' 'port/**'
)
skip=()
for pattern in "${keep[@]}"; do
    skip+=(--skip "$pattern")
done

uvx copier copy --trust --overwrite --vcs-ref="$TEMPLATE_REF" \
    "${skip[@]}" "$@" "$TEMPLATE" .

# The template's skeleton library is not wanted in a project that has one.
git ls-files -z --others --exclude-standard -- include examples tests |
    xargs -0 --no-run-if-empty rm --
find include examples tests -type d -empty -delete 2>/dev/null || true

# Put back the project's own ignore rules.
if git cat-file -e HEAD:.gitignore 2>/dev/null; then
    own=$(git show HEAD:.gitignore | grep -v -x -F -f .gitignore || true)
    if [[ -n "$own" ]]; then
        printf '\n# project rules\n%s\n' "$own" >>.gitignore
    fi
fi

git status --short
