#!/usr/bin/env bash
set -euo pipefail
# Usage: ./ops/ecr_helper.sh <aws-region> <account-id> <repo-name>
REGION="${1:-us-east-1}"
ACCOUNT="${2:?account-id required}"
REPO="${3:-k8s-python-starter}"
aws ecr describe-repositories --repository-names "$REPO" --region "$REGION" >/dev/null 2>&1 ||   aws ecr create-repository --repository-name "$REPO" --region "$REGION"
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
echo "Tag de exemplo:"
echo "docker tag k8s-python-starter:dev ${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com/${REPO}:dev"
echo "docker push ${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com/${REPO}:dev"
