#!/usr/bin/env bash
# Release notes for a tag: its section of CHANGELOG.md (without the heading)
# and a link to the changes since the previous tag.
# Usage: scripts/release_notes.sh vYYYY.MM.DD
set -euo pipefail
tag="$1"
notes=$(awk -v heading="## ${tag} " 'index($0, heading) == 1 { found = 1; next } /^## / { found = 0 } found' CHANGELOG.md)
if [ -z "${notes//[[:space:]]/}" ]; then
    echo "No CHANGELOG.md section for ${tag}" >&2
    exit 1
fi
printf '%s\n' "$notes"
previous=$(git describe --tags --abbrev=0 "${tag}^" 2>/dev/null || true)
if [ -n "$previous" ]; then
    printf '\n**Full Changelog**: %s/%s/compare/%s...%s\n' \
        "${GITHUB_SERVER_URL:-https://github.com}" "${GITHUB_REPOSITORY:-cog-neurophys-lab/dhfun2}" "$previous" "$tag"
fi
