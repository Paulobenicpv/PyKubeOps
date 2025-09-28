# ETAPA 5 – CI/CD (GitHub Actions)

Pipeline completa:
1) **Testes** (pytest)
2) **Build & Push** da imagem no **ECR** (reusable workflow `_build_push_ecr.yml`)
3) **Deploy DEV** automático
4) **Deploy HML** com aprovação (Environment: `hml`)
5) **Deploy PROD** com aprovação (Environment: `prod`)

## Pré-requisitos (Secrets no repositório)
- `AWS_REGION` (ex.: us-east-1)
- `AWS_ACCOUNT_ID` (ex.: 123456789012)
- `AWS_ROLE_TO_ASSUME` (se usar OIDC; opcionalmente use access keys)
- `KUBECONFIG_DEV_B64`, `KUBECONFIG_HML_B64`, `KUBECONFIG_PROD_B64`

## Uso
- Push na `main` → roda CI/CD completo, promovendo dev → hml → prod (com approvals).
- Deploy manual com tag específica:
  - `Actions` → `CI-CD (dev → hml → prod)` → `Run workflow` → informe `tag`.

## Observações
- O Kustomize já está com imagem referenciando ECR via placeholders `${ACCOUNT_ID}` e `${AWS_REGION}`.
- O job de deploy chama `ops/patch_placeholders.sh` automaticamente se detectar placeholders no repo.
- Você pode configurar **Environments** no GitHub (`Settings → Environments`) e adicionar **Reviewers** para gate de hml/prod.
