#!/usr/bin/env bash
set -euo pipefail

# Check for prerequisites
command -v curl >/dev/null || exit 10
command -v jq >/dev/null || exit 10

# Fetch latest release metadata (one API call)
RELEASE=$(curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2026-03-10" \
  "https://api.github.com/repos/alexhaydock/pinewall-kernel/releases/latest")

# Extract asset URL
KERNEL_URL=$(jq -r '.assets[].browser_download_url | select(endswith("vmlinux"))' <<< "$RELEASE" | head -n1)

# Download kernel
curl -fsSL -o output/vmlinux "$KERNEL_URL"
