\
#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   export AWS_REGION=us-east-1
#   export ACCOUNT_ID=123456789012
#   export TAG=dev   # or $(date +%Y%m%d%H%M) or git sha
#   ./ops/build_push_ecr.sh
#
# Requires: awscli v2, docker

: "${AWS_REGION:?Set AWS_REGION}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"
REPO="k8s-python-starter"
TAG="${TAG:-dev}"

ECR="${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
REPO_URI="${ECR}/${REPO}"

aws ecr describe-repositories --repository-names "$REPO" --region "$AWS_REGION" >/dev/null 2>&1 || \
  aws ecr create-repository --repository-name "$REPO" --region "$AWS_REGION"

aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${ECR}"

docker build -t "${REPO}:${TAG}" .
docker tag "${REPO}:${TAG}" "${REPO_URI}:${TAG}"
docker push "${REPO_URI}:${TAG}"

echo "✅ Pushed: ${REPO_URI}:${TAG}"
