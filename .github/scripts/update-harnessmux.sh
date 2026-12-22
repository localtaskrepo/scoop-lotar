#!/usr/bin/env bash
# Moves bucket/harnessmux.json to harnessmux's newest stable release. Run by
# .github/workflows/harnessmux.yml from the repository root; needs gh and sha256sum.
# A missing or wrong checksum fails before the file is touched.
set -euo pipefail

file=bucket/harnessmux.json
repo=localtaskrepo/harnessmux
targets=(x86_64-pc-windows-msvc aarch64-pc-windows-msvc)

# The release GitHub marks as latest is never a draft or a prerelease.
tag=$(gh api "repos/$repo/releases/latest" --jq .tag_name)
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "unexpected release tag: $tag"; exit 1; }
new=${tag#v}
old=$(jq -r .version "$file")
if [[ $(printf '%s\n' "$old" "$new" | sort -V | tail -n1) == "$old" ]]; then
  echo "harnessmux $old is up to date (latest release: $new)"
  exit 0
fi

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
gh release download "$tag" --repo "$repo" --dir "$dir" --pattern SHA256SUMS --pattern '*.zip'
hashes=()
for target in "${targets[@]}"; do
  archive=harnessmux-$tag-$target.zip
  line=$(grep -E "^[0-9a-f]{64}  $archive\$" "$dir/SHA256SUMS") || { echo "SHA256SUMS has no checksum for $archive"; exit 1; }
  (cd "$dir" && sha256sum --check - <<<"$line")
  hashes+=("${line%% *}")
done

base=https://github.com/$repo/releases/download/$tag/harnessmux-$tag
jq --arg version "$new" \
  --arg x64_url "$base-${targets[0]}.zip" --arg x64_hash "${hashes[0]}" \
  --arg arm64_url "$base-${targets[1]}.zip" --arg arm64_hash "${hashes[1]}" \
  '.version = $version
    | .architecture = {"64bit": {url: $x64_url, hash: $x64_hash}, arm64: {url: $arm64_url, hash: $arm64_hash}}' \
  "$file" >"$dir/new"
cat "$dir/new" >"$file"
echo "harnessmux $old -> $new"
