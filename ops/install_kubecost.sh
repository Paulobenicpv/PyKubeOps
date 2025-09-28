#!/usr/bin/env bash
set -euo pipefail
# Install Kubecost (open-source) for cost visibility.
# Usage:
#   ./ops/install_kubecost.sh

helm repo add kubecost https://kubecost.github.io/cost-analyzer/ >/dev/null
kubectl create namespace kubecost --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install kubecost kubecost/cost-analyzer -n kubecost --set kubecostToken="REPLACE_ME"
echo "Kubecost instalado. Exponha via Service/Ingress conforme necessário."
