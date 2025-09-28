#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   export AWS_REGION=us-east-1
#   export CLUSTER_NAME=my-eks
#   export VPC_ID=vpc-xxxxxxxx
#   export ACCOUNT_ID=123456789012
#   export ALB_CONTROLLER_ROLE_NAME=eks-ALB-Controller-Role
#   ./ops/install_addons.sh
#
# Requires: helm, kubectl, awscli

: "${AWS_REGION:?Set AWS_REGION}"
: "${CLUSTER_NAME:?Set CLUSTER_NAME}"
: "${VPC_ID:?Set VPC_ID}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"
: "${ALB_CONTROLLER_ROLE_NAME:?Set ALB_CONTROLLER_ROLE_NAME}"

echo "==> Installing AWS Load Balancer Controller"
helm repo add eks https://aws.github.io/eks-charts >/dev/null
kubectl apply -f deploy/platform/addons/alb-controller/serviceaccount.yaml
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller   -n kube-system   -f deploy/platform/addons/alb-controller/values.yaml   --set clusterName="${CLUSTER_NAME}"   --set region="${AWS_REGION}"   --set vpcId="${VPC_ID}"   --set serviceAccount.create=false

echo "==> Installing External Secrets Operator"
helm repo add external-secrets https://charts.external-secrets.io >/dev/null
helm upgrade --install external-secrets external-secrets/external-secrets   -n external-secrets --create-namespace   -f deploy/platform/addons/external-secrets/values.yaml

echo "==> (Optional) Installing Argo CD"
read -p "Install Argo CD as well? (y/N): " yn
if [[ "${yn:-N}" =~ ^[Yy]$ ]]; then
  helm repo add argo https://argoproj.github.io/argo-helm >/dev/null
  kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
  helm upgrade --install argocd argo/argo-cd     -n argocd     -f deploy/platform/addons/argocd/values.yaml
  echo "Argo CD server will be exposed via LoadBalancer (check EXTERNAL-IP)."
fi

echo "✅ Add-ons installed."
