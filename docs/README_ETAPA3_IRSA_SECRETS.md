# ETAPA 3 – IRSA & Segredos (AWS Secrets Manager)

Nesta etapa você:
1) Cria **IAM Roles** por ambiente (dev/hml/prod) vinculados via **IRSA** ao `ServiceAccount app-sa`.
2) Provisiona **SecretStore** e **ExternalSecret** por ambiente.
3) Mantém segredos no **AWS Secrets Manager**:
   - `/k8s-python-starter/dev/EXAMPLE_API_KEY`
   - `/k8s-python-starter/hml/EXAMPLE_API_KEY`
   - `/k8s-python-starter/prod/EXAMPLE_API_KEY`

## 0) Pré-requisitos
- OIDC habilitado no cluster EKS.
- AWS CLI v2 autenticado.
- External Secrets Operator instalado (ETAPA 2).

## 1) Criar roles IRSA com política de leitura no Secrets Manager
```bash
export AWS_REGION=us-east-1
export ACCOUNT_ID=123456789012
# Consulte em: aws eks describe-cluster --name <CLUSTER_NAME> --query "cluster.identity.oidc.issuer" --output text | sed 's|https://||'
export OIDC_PROVIDER_URL=oidc.eks.us-east-1.amazonaws.com/id/XXXXXXXXXXXXXXXXXXXX

chmod +x ops/create_irsa_roles.sh
./ops/create_irsa_roles.sh
```
Isso cria/garante:
- `k8s-dev-app-sa-role`
- `k8s-hml-app-sa-role`
- `k8s-prod-app-sa-role`
E policies específicas com acesso a `arn:aws:secretsmanager:${AWS_REGION}:${ACCOUNT_ID}:secret:/k8s-python-starter/*`

## 2) Anotar os ServiceAccounts via patch (kustomize overlays)
Já entregamos `patch-serviceaccount.yaml` em `deploy/overlays/{dev,hml,prod}` com a **annotation** IRSA.
Se necessário, troque o nome do role nos patches.

## 3) SecretStore & ExternalSecret por ambiente
Aplicamos `secretstore.yaml` e `externalsecret.yaml` nos overlays dev/hml/prod.
Garanta que os segredos existam no **Secrets Manager**:
- `/k8s-python-starter/dev/EXAMPLE_API_KEY`, etc.

## 4) Deploy
```bash
make dev   # cria namespace app-dev, SA anotado, SecretStore/ExternalSecret
make hml
make prod
```

## 5) Verificação
```bash
kubectl -n app-dev get sa app-sa -o yaml | grep eks.amazonaws.com/role-arn -A1
kubectl -n app-dev get externalsecret,secret
```
O `ExternalSecret` deve materializar `Secret/app-secrets`.

> Dica: Para chaves adicionais, basta adicionar novas entradas em `externalsecret.yaml` e criar as chaves correspondentes no Secrets Manager.
