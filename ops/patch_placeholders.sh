\
#!/usr/bin/env bash
set -euo pipefail
# Usage:
#   ./ops/patch_placeholders.sh <ACCOUNT_ID> <AWS_REGION>
# This script replaces ${ACCOUNT_ID} and ${AWS_REGION} placeholders in Kustomize files.

ACCOUNT_ID="${1:?ACCOUNT_ID required}"
AWS_REGION="${2:?AWS_REGION required}"

files=$(grep -RIl --include="*.yaml" --include="Makefile" '\${ACCOUNT_ID}\|\${AWS_REGION}' deploy Makefile || true)
if [ -z "$files" ]; then
  echo "No placeholders found."
  exit 0
fi

for f in $files; do
  tmp="$f.tmp"
  sed -e "s|\${ACCOUNT_ID}|${ACCOUNT_ID}|g" -e "s|\${AWS_REGION}|${AWS_REGION}|g" "$f" > "$tmp"
  mv "$tmp" "$f"
  echo "Patched: $f"
done

echo "✅ Placeholders stamped with ACCOUNT_ID=${ACCOUNT_ID}, AWS_REGION=${AWS_REGION}"
