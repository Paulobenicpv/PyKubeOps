#!/usr/bin/env bash
set -euo pipefail
# Usage:
#   export AWS_REGION=us-east-1
#   export CLUSTER_NAME=my-eks
#   export ACCOUNT_ID=123456789012
#   ./ops/install_observability.sh

: "${AWS_REGION:?Set AWS_REGION}"
: "${CLUSTER_NAME:?Set CLUSTER_NAME}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"

echo "==> kube-prometheus-stack"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring apply -f deploy/platform/observability/grafana-dashboards/configmap.yaml
helm upgrade --install kps prometheus-community/kube-prometheus-stack   -n monitoring   -f deploy/platform/observability/kube-prometheus-stack/values.yaml

echo "==> ServiceMonitor da app (lembre de habilitar /metrics no app)"
kubectl apply -f deploy/platform/observability/servicemonitor-app.yaml

echo "==> Alerting rules"
kubectl -n monitoring apply -f deploy/platform/observability/alerting-rules.yaml

echo "==> (Opção A) Logs no CloudWatch (Fluent Bit)"
read -p "Instalar Fluent Bit/CloudWatch? (y/N): " yn
if [[ "${yn:-N}" =~ ^[Yy]$ ]]; then
  helm repo add fluent https://fluent.github.io/helm-charts >/dev/null
  helm upgrade --install fluent-bit fluent/fluent-bit     -n logging --create-namespace     -f deploy/platform/logging/fluent-bit/values.yaml
  echo "Lembre de criar IRSA para fluent-bit (role: eks-fluent-bit-role)."
fi

echo "==> (Opção B) Loki + Promtail"
read -p "Instalar Loki+Promtail? (y/N): " yn2
if [[ "${yn2:-N}" =~ ^[Yy]$ ]]; then
  helm repo add grafana https://grafana.github.io/helm-charts >/dev/null
  helm upgrade --install loki grafana/loki-stack     -n logging --create-namespace     -f deploy/platform/logging/loki-stack/values.yaml
fi

echo "==> OpenTelemetry Collector (mínimo)"
kubectl apply -f deploy/platform/otel/otel-collector.yaml

echo "✅ Observabilidade instalada."
