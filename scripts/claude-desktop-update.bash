#!/bin/bash

# You need to import the Anthropic PGP key for verification to work:
# curl -sSf https://downloads.claude.ai/claude-desktop/key.asc -o /tmp/anthropic.asc
# gpg --no-default-keyring --keyring trustedkeys.kbx --import /tmp/anthropic.asc

set -euo pipefail

dirname="$(realpath "$(dirname "$0")")"

R=https://downloads.claude.ai/claude-desktop/apt/stable
D=$R/dists/stable
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"

# Download and verify the Release and Packages files
curl -sSf -O "$D/Release" -O "$D/Release.gpg" -o Packages "$D/main/binary-amd64/Packages"
gpgv -q Release.gpg Release 2>/dev/null
grep -q " $(sha512sum Packages | cut -d' ' -f1) .* main/binary-amd64/Packages$" Release

# Compare local and latest versions
latest=$(awk '/^Version:/{print $2}' Packages | sort -V | tail -1)
ours=$(ls "${dirname}/../dev-util/claude-desktop"/*.ebuild | sed 's/.*-\(.*\)\.ebuild/\1/' | sort -V | tail -1)
if [[ $latest == "$ours" ]]; then
	echo "up to date ($ours)"
else
	echo "new: $latest (have $ours)"
fi

echo "Latest distfiles:"
f=$(awk -v v="$latest" '/^Version:/{x=$2} /^Filename:/ && x == v {print $2}' Packages)
echo "$R/$f"
echo "$R/${f/_amd64/_arm64}"
