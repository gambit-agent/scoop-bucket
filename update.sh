#!/usr/bin/env bash
# Writes the version and checksum of a release of Gambit into bucket/gambit.json: ./update.sh [VERSION]
set -euo pipefail
cd "$(dirname "$0")"
releases=https://github.com/gambit-agent/gambit/releases
version=${1:-$(curl -fsSL "$releases/latest/download/manifest.json" | jq -r .version)}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Not a full release: $version" >&2; exit 1; }
hash=$(curl -fsSL "$releases/download/v$version/SHA256SUMS" | awk '{ sub(/^\*/, "", $2) } $2 == "gambit-windows-x64.exe" { print $1 }')
[[ $hash =~ ^[0-9a-f]{64}$ ]] || { echo "No checksum" >&2; exit 1; }
jq --indent 4 --arg v "$version" --arg h "$hash" --arg r "$releases" \
  '.version = $v | .architecture["64bit"] = { url: "\($r)/download/v\($v)/gambit-windows-x64.exe#/gambit.exe", hash: $h }' \
  bucket/gambit.json > new.json
mv new.json bucket/gambit.json
echo "$version"
