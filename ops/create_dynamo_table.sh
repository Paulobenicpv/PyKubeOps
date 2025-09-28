#!/usr/bin/env bash
set -euo pipefail
# Usage: ./ops/create_dynamo_table.sh <table-name> <region>
TABLE="${1:?table}"
REGION="${2:-us-east-1}"
aws dynamodb create-table   --table-name "$TABLE"   --attribute-definitions AttributeName=pk,AttributeType=S   --key-schema AttributeName=pk,KeyType=HASH   --billing-mode PAY_PER_REQUEST   --region "$REGION"
echo "⏳ Aguardando tabela..."
aws dynamodb wait table-exists --table-name "$TABLE" --region "$REGION"
echo "✅ DynamoDB $TABLE criado."
