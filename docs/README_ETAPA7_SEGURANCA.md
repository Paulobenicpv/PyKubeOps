# ETAPA 7 – Segurança e Conformidade

Inclui:
- **Kyverno** (instalação via Helm) e **políticas**:
  - Proibir tag `:latest`
  - Exigir `resources` (CPU/Mem) em containers
  - `runAsNonRoot`, `readOnlyRootFilesystem`, `drop ALL`, `no privilege escalation`, `seccompProfile: RuntimeDefault`
  - **verifyImages**: exigir imagens **assinadas com cosign** (política aponta para chave pública)
- **Pod Security Admission (PSA)** com perfil **restricted** nos namespaces (`app`, `app-dev`, `app-hml`, `app-prod`)
- **Trivy** no CI para varredura (fs + image)
- **Assinatura de imagens** com `cosign` (local ou via GitHub Actions)
- **WAFv2** (associação no ALB, via annotation) e orientação de rate limiting

## 1) Instalar Kyverno
```bash
helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update
helm upgrade --install kyverno kyverno/kyverno -n kyverno --create-namespace -f deploy/platform/security/kyverno/values.yaml
# Aplicar políticas
kubectl apply -f deploy/platform/security/kyverno/policies/
```

## 2) Pod Security Admission (PSA)
Namespaces já recebem rótulos `restricted` (enforce/audit/warn). Se necessário:
```bash
kubectl label ns app pod-security.kubernetes.io/enforce=restricted --overwrite
kubectl label ns app-dev pod-security.kubernetes.io/enforce=restricted --overwrite
kubectl label ns app-hml pod-security.kubernetes.io/enforce=restricted --overwrite
kubectl label ns app-prod pod-security.kubernetes.io/enforce=restricted --overwrite
```

## 3) Cosign – Geração de chaves e assinatura
```bash
# gerar chaves e publicar chave pública em ConfigMap no ns kyverno
chmod +x ops/cosign_generate_keys.sh
./ops/cosign_generate_keys.sh

# assinar imagem do ECR
./ops/cosign_sign_image.sh <ACCOUNT_ID> <AWS_REGION> <TAG> .cosign/cosign.key
```

### Kyverno verifyImages
Edite `deploy/platform/security/kyverno/policies/verify-images.yaml` e substitua `{{COSIGN_PUBLIC_KEY_PEM}}` pelo conteúdo da sua `cosign.pub` **ou** adapte para carregar da ConfigMap `kyverno-cosign-pub`.

## 4) Trivy no CI
Já integrado no workflow `_build_push_ecr.yml` (FS + image). O pipeline **falha** em vulnerabilidades CRITICAL/HIGH.

## 5) WAFv2 / Rate limiting (opcional)
Associe um **Web ACL** ao ALB via annotation no Ingress (prod):
```yaml
metadata:
  annotations:
    alb.ingress.kubernetes.io/wafv2-acl-arn: arn:aws:wafv2:REGION:ACCOUNT_ID:regional/webacl/NAME/ID
```
Crie regras **rate-based** no WAF para limitar requests por IP/URI.

## 6) Dicas
- Ative **OPA/Kyverno** logs/auditoria para acompanhar bloqueios.
- Ajuste políticas conforme a necessidade de sidecars/agents.
- Combine com **NetworkPolicies** (já há uma base no projeto) para Zero Trust.
