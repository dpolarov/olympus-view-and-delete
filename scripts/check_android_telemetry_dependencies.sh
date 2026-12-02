#!/usr/bin/env bash
# Reject known Google telemetry-bearing SDK families in resolved Play runtime.
# This is a dependency guard, not a proof of absence of all network traffic.
set -euo pipefail
cd "$(dirname "$0")/../android"
report="$(mktemp)"
trap 'rm -f "$report"' EXIT
bash ./gradlew :app:dependencies --configuration playReleaseRuntimeClasspath --console=plain > "$report"
cat "$report"
if grep -E 'com\.google\.(mlkit|android\.gms|firebase|android\.datatransport):' "$report"; then
  echo "ERROR: unexpected Google SDK dependency in Play runtime" >&2
  exit 1
fi
if grep -q ' FAILED' "$report"; then
  echo "ERROR: unresolved Android runtime dependency" >&2
  exit 1
fi
grep -Fq 'com.journeyapps:zxing-android-embedded:4.3.0' "$report"
echo "Local ZXing present; prohibited Google SDK families absent from dependency report."
