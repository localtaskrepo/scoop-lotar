#!/usr/bin/env bash
# Moves bucket/autospec.json to autospec's newest stable release. Run by
# .github/workflows/autospec.yml from the repository root; needs gh, jq and sha256sum.
# A missing or wrong checksum fails before the file is touched.
set -euo pipefail

file=bucket/autospec.json
repo=localtaskrepo/autospec

# The release GitHub marks as latest is never a draft or a prerelease.
tag=$(gh api "repos/$repo/releases/latest" --jq .tag_name)
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "unexpected release tag: $tag"; exit 1; }
new=${tag#v}
old=$(jq -r .version "$file")
if [[ $(printf '%s\n' "$old" "$new" | sort -V | tail -n1) == "$old" ]]; then
  echo "autospec $old is up to date (latest release: $new)"
  exit 0
fi

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
name=autospec-$tag-windows-x64
gh release download "$tag" --repo "$repo" --dir "$dir" --pattern "$name.sha256" --pattern "$name.zip"
# PowerShell writes this checksum file: uppercase, with a carriage return.
line=$(tr -d '\r' <"$dir/$name.sha256" | grep -E "^[0-9A-Fa-f]{64}  $name\.zip\$") || { echo "no checksum for $name.zip"; exit 1; }
hash=$(tr '[:upper:]' '[:lower:]' <<<"${line%% *}")
(cd "$dir" && sha256sum --check - <<<"$hash  $name.zip")

jq --arg version "$new" --arg url "https://github.com/$repo/releases/download/$tag/$name.zip" --arg hash "$hash" \
  '.version = $version | .architecture = {"64bit": {url: $url, hash: $hash}}' "$file" >"$dir/new"
cat "$dir/new" >"$file"
echo "autospec $old -> $new"
