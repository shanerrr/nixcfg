#!/usr/bin/env bash
# Pull the latest bun, claude-code and antigravity-cli release manifests into this folder.
# Adapted from nixpkgs' pkgs/by-name/{cl/claude-code,an/antigravity-cli}/update.sh.
# Usage: pkgs/update.sh && sudo nixos-rebuild switch --flake .#<host>
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
trap 'rm -f claude-code.json.tmp' EXIT

# claude-code: the release server publishes the exact manifest nixpkgs consumes.
claudeBase=https://downloads.claude.ai/claude-code-releases
claudeVersion=$(curl -fsSL "$claudeBase/latest")
curl -fsSL "$claudeBase/$claudeVersion/manifest.zst.json" -o claude-code.json.tmp
jq -e --arg v "$claudeVersion" '.version == $v' claude-code.json.tmp >/dev/null
mv claude-code.json.tmp claude-code.json
echo "claude-code     $claudeVersion"

# bun: GitHub's latest release, same baseline build nixpkgs uses (both hosts are x86_64-linux).
bunTag=$(curl -fsSL https://api.github.com/repos/oven-sh/bun/releases/latest | jq -er .tag_name)
bunUrl="https://github.com/oven-sh/bun/releases/download/$bunTag/bun-linux-x64-baseline.zip"
bunHash=$(nix --extra-experimental-features 'nix-command flakes' store prefetch-file --json "$bunUrl" | jq -er .hash)
jq -n --arg version "${bunTag#bun-v}" --arg url "$bunUrl" --arg hash "$bunHash" \
  '{version: $version, url: $url, hash: $hash}' >bun.json
echo "bun             ${bunTag#bun-v}"

# antigravity-cli: convert Google's manifest into nixpkgs' sources.json shape.
agyBase=https://storage.googleapis.com/antigravity-public/antigravity-cli
agyVersion=$(curl -fsSL "$agyBase/latest")
manifest=$(curl -fsSL "$agyBase/$agyVersion/manifest.json")

declare -A platforms=(
  [x86_64-linux.glibc]=linux-x64
  [x86_64-linux.musl]=linux-x64-musl
  [aarch64-linux.glibc]=linux-arm
  [aarch64-linux.musl]=linux-arm-musl
  [aarch64-darwin.libSystem]=darwin-arm
)

sources=$(jq -n --arg version "$agyVersion" '{version: $version, platforms: {}}')
for platform in "${!platforms[@]}"; do
  # releases don't always ship every platform (1.6.x dropped musl); the build errors if ours is missing
  entry=$(jq -e --arg p "${platforms[$platform]}" '.platforms[$p]' <<<"$manifest") || continue
  url=$(jq -r .url <<<"$entry")
  hash=$(nix --extra-experimental-features nix-command hash convert \
    --hash-algo sha512 --to sri "$(jq -r .sha512 <<<"$entry")")
  sources=$(jq --arg system "${platform%.*}" --arg libc "${platform#*.}" \
    --arg url "$url" --arg hash "$hash" \
    '.platforms[$system][$libc] = {url: $url, hash: $hash}' <<<"$sources")
done
# never replace a good manifest with one that lacks our platform
jq -e '.platforms["x86_64-linux"].glibc' <<<"$sources" >/dev/null
jq -S . <<<"$sources" >antigravity-cli.json
echo "antigravity-cli $agyVersion"
