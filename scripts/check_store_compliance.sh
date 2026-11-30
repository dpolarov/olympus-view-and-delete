#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
git init -q "$work/playbook"
git -C "$work/playbook" fetch --depth=1 https://github.com/mjmirza/app-store-compliance.git ea03f4bf8e21e78c9a2e554e7630a1ab3302fbfd
git -C "$work/playbook" checkout --detach FETCH_HEAD
# Only audit the Android Play source, not macOS or the GitHub-only manifest.
# Keep the original app root for Flutter dependencies and readiness evidence.
mkdir -p "$work/app"
git -C "$root" archive HEAD | tar -xf - -C "$work/app"
rm -rf "$work/app/macos" "$work/app/ios" "$work/app/android/app/src/github" \
  "$work/app/.github" "$work/app/docs" "$work/app/scripts" "$work/app/test" "$work/app/web"
# Keep the real privacy policy URL as listing evidence, not website analytics.
printf 'Privacy policy: https://dpolarov.github.io/olympus-view-and-delete/privacy.html\n' > "$work/app/privacy-policy.md"
bash "$work/playbook/agent-os/hooks/app-store-compliance-guard.sh" "$work/app" 2>&1 | tee "$root/compliance-report.txt"
