#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   export AWS_REGION=us-east-1
#   export VELERO_BUCKET=my-eks-backups
#   export ACCOUNT_ID=123456789012
#   export VELERO_ROLE_NAME=eks-velero-role
#   ./ops/install_velero.sh
#
# Requires: velero CLI OR helm + kubectl + awscli
# This script uses Helm install.

: "${AWS_REGION:?Set AWS_REGION}"
: "${VELERO_BUCKET:?Set VELERO_BUCKET}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"
: "${VELERO_ROLE_NAME:?Set VELERO_ROLE_NAME}"

helm repo add vmware-tanzu https://vmware-tanzu.github.io/helm-charts >/dev/null

kubectl create namespace velero --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install velero vmware-tanzu/velero   -n velero   --set configuration.provider=aws   --set credentials.useSecret=false   --set initContainers[0].name=velero-plugin-for-aws   --set initContainers[0].image=velero/velero-plugin-for-aws:v1.9.0   --set initContainers[0].volumeMounts[0].mountPath=/target   --set initContainers[0].volumeMounts[0].name=plugins   --set configuration.backupStorageLocation.name=default   --set configuration.backupStorageLocation.bucket=${VELERO_BUCKET}   --set configuration.backupStorageLocation.config.region=${AWS_REGION}   --set configuration.volumeSnapshotLocation.name=default   --set configuration.volumeSnapshotLocation.config.region=${AWS_REGION}   --set serviceAccount.server.create=true   --set serviceAccount.server.name=velero   --set serviceAccount.server.annotations."eks\.amazonaws\.com/role-arn"="arn:aws:iam::${ACCOUNT_ID}:role/${VELERO_ROLE_NAME}"

kubectl -n velero apply -f deploy/platform/operations/velero/schedules.yaml

echo "✅ Velero instalado e schedules aplicados."
