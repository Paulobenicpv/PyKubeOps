#!/usr/bin/env bash
set -euo pipefail
# Instala Argo Rollouts controller via kubectl (manifest oficial) ou Helm.
read -p "Instalar via (1) kubectl manifest oficial ou (2) Helm? [1/2]: " mode
if [ "${mode:-1}" = "2" ]; then
  helm repo add argo https://argoproj.github.io/argo-helm >/dev/null
  kubectl create namespace argo-rollouts --dry-run=client -o yaml | kubectl apply -f -
  helm upgrade --install argo-rollouts argo/argo-rollouts -n argo-rollouts
else
  kubectl create namespace argo-rollouts --dry-run=client -o yaml | kubectl apply -f -
  kubectl apply -n argo-rollouts -f https://raw.githubusercontent.com/argoproj/argo-rollouts/stable/manifests/install.yaml
fi
echo "✅ Argo Rollouts instalado."
