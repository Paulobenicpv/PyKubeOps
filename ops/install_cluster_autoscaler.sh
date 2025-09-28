#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   export AWS_REGION=us-east-1
#   export CLUSTER_NAME=my-eks
#   export ACCOUNT_ID=123456789012
#   export CA_ROLE_NAME=eks-cluster-autoscaler-role
#   ./ops/install_cluster_autoscaler.sh

: "${AWS_REGION:?Set AWS_REGION}"
: "${CLUSTER_NAME:?Set CLUSTER_NAME}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"
: "${CA_ROLE_NAME:?Set CA_ROLE_NAME}"

helm repo add autoscaler https://kubernetes.github.io/autoscaler >/dev/null
kubectl create namespace kube-system --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install cluster-autoscaler autoscaler/cluster-autoscaler --version 9.38.0   -n kube-system   --set autoDiscovery.clusterName="${CLUSTER_NAME}"   --set awsRegion="${AWS_REGION}"   --set rbac.serviceAccount.create=true   --set rbac.serviceAccount.name=cluster-autoscaler   --set rbac.serviceAccount.annotations."eks\.amazonaws\.com/role-arn"="arn:aws:iam::${ACCOUNT_ID}:role/${CA_ROLE_NAME}"   --set extraArgs.balance-similar-node-groups=true   --set extraArgs.skip-nodes-with-local-storage=false   --set extraArgs.skip-nodes-with-system-pods=false   --set extraArgs.scan-interval=10s

echo "✅ Cluster Autoscaler instalado."
