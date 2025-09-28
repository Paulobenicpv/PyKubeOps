#!/usr/bin/env bash
set -euo pipefail
# Signs an ECR image with cosign using key pair.
# Usage:
#   ./ops/cosign_sign_image.sh <ACCOUNT_ID> <AWS_REGION> <TAG> [KEY_PATH]
ACCOUNT_ID="${1:?ACCOUNT_ID}"
AWS_REGION="${2:?AWS_REGION}"
TAG="${3:?TAG}"
KEY_PATH="${4:-.cosign/cosign.key}"
IMAGE="${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/k8s-python-starter:${TAG}"

COSIGN_PASSWORD="${COSIGN_PASSWORD:-}" cosign sign --key "${KEY_PATH}" "${IMAGE}"
echo "✅ Signed: ${IMAGE}"
