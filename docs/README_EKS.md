# Guia Rápido – EKS (AWS)

## Pré-requisitos
- EKS criado com **OIDC Provider** habilitado (para IRSA).
- **AWS Load Balancer Controller** instalado.
- **External Secrets Operator** instalado.
- `kubectl` apontando para o cluster e permissões de admin.

## 1) Namespaces & Base
```bash
kubectl apply -k deploy/base
```

## 2) IRSA para o `app-sa`
Crie um **IAM Role** com trust no OIDC do cluster e política de acesso ao Secrets Manager:
- Trust principal: `sts:AssumeRoleWithWebIdentity` para o **service account** `app-sa` no **namespace** `app`.
- Política mínima: `secretsmanager:GetSecretValue` no(s) segredo(s) que você precisa.

Anote o ARN do role e adicione como anotação no `serviceAccount` do Deployment (ex.: `eks.amazonaws.com/role-arn: arn:aws:iam::<acc>:role/<role-name>`).

## 3) External Secrets
```bash
kubectl apply -f deploy/platform/external-secrets/namespace.yaml
kubectl apply -f deploy/platform/external-secrets/secretstore.yaml
kubectl apply -f deploy/platform/external-secrets/example-external-secret.yaml
```
Crie o segredo no Secrets Manager (ex.: chave `/k8s-python-starter/EXAMPLE_API_KEY`).

## 4) ALB + TLS (prod)
- Gere/importe um certificado em **ACM** na mesma região do cluster.
- Coloque o **ARN** do certificado em `deploy/overlays/prod/patch-ingress-tls.yaml`.
- Verifique as anotações de `alb.ingress.kubernetes.io/*` no `Ingress`.

## 5) Deploy por ambiente
```bash
make dev   # app.dev.example.com
make hml   # app.hml.example.com
make prod  # app.example.com (HTTPS via ACM)
```

## 6) CI/CD (GitHub)
- Configure secrets:
  - `KUBECONFIG_DEV_B64`, `KUBECONFIG_HML_B64`, `KUBECONFIG_PROD_B64` (conteúdo do kubeconfig em base64).
- Para ECR, ajuste a pipeline para usar seu registry ou use GHCR.

## 7) Observabilidade (sugestão)
- Prometheus/Grafana via kube-prometheus-stack (Helm).
- Logs no CloudWatch (Fluent Bit) ou Loki.
- Tracing com OpenTelemetry.

## 8) Segurança
- Kyverno/OPA para policies (no-root, sem :latest, resources obrigatórios).
- Scan de imagem (Trivy) + SBOM.
- `NetworkPolicy` restritiva por namespace/app.
