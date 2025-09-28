#!/usr/bin/env bash
set -euo pipefail
# Replace placeholders in addon manifests (ACCOUNT_ID, AWS_REGION, CLUSTER_NAME, VPC_ID, ALB_CONTROLLER_ROLE_NAME)
ACCOUNT_ID="${1:?ACCOUNT_ID}"
AWS_REGION="${2:?AWS_REGION}"
CLUSTER_NAME="${3:?CLUSTER_NAME}"
VPC_ID="${4:?VPC_ID}"
ALB_CONTROLLER_ROLE_NAME="${5:?ALB_CONTROLLER_ROLE_NAME}"

files=$(grep -RIl --include="*.yaml" '\${ACCOUNT_ID}\|\${AWS_REGION}\|\${CLUSTER_NAME}\|\${VPC_ID}\|\${ALB_CONTROLLER_ROLE_NAME}' deploy || true)
if [ -z "$files" ]; then
  echo "No placeholders found."
  exit 0
fi

for f in $files; do
  tmp="$f.tmp"
  sed -e "s|\${ACCOUNT_ID}|${ACCOUNT_ID}|g"       -e "s|\${AWS_REGION}|${AWS_REGION}|g"       -e "s|\${CLUSTER_NAME}|${CLUSTER_NAME}|g"       -e "s|\${VPC_ID}|${VPC_ID}|g"       -e "s|\${ALB_CONTROLLER_ROLE_NAME}|${ALB_CONTROLLER_ROLE_NAME}|g"       "$f" > "$tmp"
  mv "$tmp" "$f"
  echo "Patched: $f"
done

echo "✅ Placeholders stamped."
