# ETAPA 10 – Dados & Integrações (RDS Postgres, S3, DynamoDB)

Inclui:
- Checks de prontidão para **Postgres (RDS)**, **S3** e **DynamoDB**
- **ExternalSecrets** e **ConfigMaps** por ambiente (`dev/hml/prod`) para DSN, bucket e tabela
- **IAM Policies** exemplo para S3/Dynamo/DBe IAM auth (opcional)
- Scripts para criar **S3 bucket** e **DynamoDB table**

## 1) Variáveis e Segredos
Crie estes segredos no Secrets Manager (por ambiente):
- `/k8s-python-starter/<env>/DB_DSN` — ex.: `postgresql://user:pass@rds-endpoint:5432/dbname`
- `/k8s-python-starter/<env>/S3_BUCKET`
- `/k8s-python-starter/<env>/DYNAMO_TABLE`

Os overlays já possuem `externalsecret-data.yaml` que materializa `app-secrets-data` e `configmap-data.yaml` com flags `ENABLE_READY_*`.

## 2) Permissões IAM (IRSA da app)
Anexe ao **role do app-sa** (por ambiente) as policies necessárias:
- `iam-policies/app-s3-policy.json` (substitua `${S3_BUCKET_NAME}`)
- `iam-policies/app-dynamodb-policy.json` (substitua `${DYNAMO_TABLE_NAME}`, `${AWS_REGION}`, `${ACCOUNT_ID}`)
- (Opcional) `iam-policies/app-rds-iam-auth-policy.json` se for usar **RDS IAM Auth**

> Lembre de atualizar o `SecretStore`/IRSA (Etapa 3) para a SA do namespace correspondente.

## 3) RDS Postgres
- Use DSN padrão com usuário/senha OU **RDS IAM Auth** (token).  
- Para IAM Auth, gere o token no app (psycopg suporta) e use a policy `rds-db:connect` (template incluso).

## 4) S3 & Dynamo
Crie recursos com os scripts:
```bash
./ops/create_s3_bucket.sh meu-bucket us-east-1
./ops/create_dynamo_table.sh minha-tabela us-east-1
```
Atualize os segredos com os nomes criados.

## 5) Readiness checks
A rota `/readyz` agora verifica:
- DB (`DB_DSN`) quando `ENABLE_READY_DB=true`
- S3 (`S3_BUCKET`) quando `ENABLE_READY_S3=true`
- Dynamo (`DYNAMO_TABLE`) quando `ENABLE_READY_DDB=true`

## 6) Deploy
```bash
make dev   # ou hml/prod
```
Confirme:
```bash
kubectl -n app-dev get secret app-secrets-data -o yaml
kubectl -n app-dev get cm app-config-data -o yaml
kubectl -n app-dev exec deploy/app -- env | egrep 'DB_DSN|S3_BUCKET|DYNAMO_TABLE|ENABLE_READY'
```

## 7) Observações
- Configure **security groups**/network (subnets privadas, SGs) para o RDS.
- Para tráfego de saída no cluster, garanta **NAT Gateway** ou egress permitido para S3/Dynamo.
- Use **migrations** (ex.: Alembic) conforme sua necessidade de schema.
