#!/usr/bin/env bash
set -euo pipefail
# Pequeno teste de backup/restore com Velero
NAMESPACE="${1:-app-dev}"

echo "==> Criando objeto fake"
kubectl -n "$NAMESPACE" create configmap velero-test --from-literal=ok=1 --dry-run=client -o yaml | kubectl apply -f -

echo "==> Backup"
velero backup create test-backup-$(date +%s) --include-namespaces "$NAMESPACE" --wait

echo "==> Delete objeto"
kubectl -n "$NAMESPACE" delete configmap velero-test

echo "==> Restore último backup"
LAST=$(velero backup get -o json | jq -r '.items|sort_by(.status.completionTimestamp)|last|.metadata.name')
velero restore create --from-backup "$LAST" --wait

echo "==> Conferindo objeto restaurado"
kubectl -n "$NAMESPACE" get cm velero-test -o yaml
