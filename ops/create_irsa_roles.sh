#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   export AWS_REGION=us-east-1
#   export ACCOUNT_ID=123456789012
#   export OIDC_PROVIDER_URL=oidc.eks.us-east-1.amazonaws.com/id/XXXXXXXXXXXXXXXXXXXX
#   ./ops/create_irsa_roles.sh
#
# Creates per-env IRSA roles for app-sa with Secrets Manager read policy.

: "${AWS_REGION:?Set AWS_REGION}"
: "${ACCOUNT_ID:?Set ACCOUNT_ID}"
: "${OIDC_PROVIDER_URL:?Set OIDC_PROVIDER_URL}"

for ENV in dev hml prod; do
  ROLE_NAME="k8s-${ENV}-app-sa-role"
  NAMESPACE="app-${ENV}"
  SA="app-sa"

  echo "==> Creating IAM policy for ${ENV}"
  POLICY_DOC=$(mktemp)
  cat > "$POLICY_DOC" <<'JSON'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadSpecificSecrets",
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ],
      "Resource": [
        "arn:aws:secretsmanager:${AWS_REGION}:${ACCOUNT_ID}:secret:/k8s-python-starter/*"
      ]
    }
  ]
}
JSON
  # stamp placeholders
  sed -i "s|\${AWS_REGION}|${AWS_REGION}|g; s|\${ACCOUNT_ID}|${ACCOUNT_ID}|g" "$POLICY_DOC"

  POLICY_ARN=$(aws iam create-policy --policy-name "${ROLE_NAME}-secrets" --policy-document file://"$POLICY_DOC" --query 'Policy.Arn' --output text ||                aws iam list-policies --scope Local --query "Policies[?PolicyName=='${ROLE_NAME}-secrets'].Arn" --output text)
  echo "Policy ARN: $POLICY_ARN"

  echo "==> Creating trust policy for ${ENV} (IRSA)"
  TRUST_DOC=$(mktemp)
  cat > "$TRUST_DOC" <<JSON
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${ACCOUNT_ID}:oidc-provider/${OIDC_PROVIDER_URL}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "${OIDC_PROVIDER_URL}:aud": "sts.amazonaws.com",
          "${OIDC_PROVIDER_URL}:sub": "system:serviceaccount:${NAMESPACE}:${SA}"
        }
      }
    }
  ]
}
JSON

  echo "==> Creating/attaching role ${ROLE_NAME}"
  aws iam create-role --role-name "${ROLE_NAME}" --assume-role-policy-document file://"$TRUST_DOC" --description "IRSA role for ${NAMESPACE}/${SA}" || true
  aws iam attach-role-policy --role-name "${ROLE_NAME}" --policy-arn "$POLICY_ARN" || true

  echo " - Annotate ServiceAccount with: arn:aws:iam::${ACCOUNT_ID}:role/${ROLE_NAME}"
done

echo "✅ IRSA roles created/ensured for dev/hml/prod."
