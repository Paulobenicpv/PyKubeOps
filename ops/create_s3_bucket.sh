#!/usr/bin/env bash
set -euo pipefail
# Usage: ./ops/create_s3_bucket.sh <bucket-name> <region>
BUCKET="${1:?bucket}"
REGION="${2:-us-east-1}"
aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" ${REGION!="us-east-1" and f'--create-bucket-configuration LocationConstraint={REGION}' or ''}
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
echo "✅ S3 bucket $BUCKET criado com versionamento."
