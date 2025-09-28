#!/usr/bin/env bash
set -euo pipefail
# Generates cosign key-pair and stores public key in a ConfigMap for Kyverno verifyImages policy.

KEY_DIR="${1:-.cosign}"
NAMESPACE="kyverno"

mkdir -p "$KEY_DIR"
cosign generate-key-pair --yes --output-key "$KEY_DIR/cosign.key" --output-pub "$KEY_DIR/cosign.pub"

echo "==> Creating/Updating ConfigMap kyverno-cosign-pub in namespace ${NAMESPACE}"
kubectl -n "${NAMESPACE}" create configmap kyverno-cosign-pub --from-file=cosign.pub="$KEY_DIR/cosign.pub" --dry-run=client -o yaml | kubectl apply -f -
echo "✅ Keys generated at $KEY_DIR. Remember to keep cosign.key safe."
