# ETAPA 2 – Add-ons EKS (AWS)

Esta etapa instala e configura os componentes obrigatórios/recomendados no cluster EKS:

- **AWS Load Balancer Controller** (cria e gerencia ALBs/NLBs a partir dos Ingress/Services)
- **External Secrets Operator** (sincroniza segredos do AWS Secrets Manager para Secrets do K8s)
- **Argo CD** (opcional – GitOps)

## 0) Pré-requisitos
- `kubectl`, `helm`, `awscli v2`
- Cluster EKS com OIDC habilitado
- Variáveis:
  - `AWS_REGION`, `CLUSTER_NAME`, `VPC_ID`, `ACCOUNT_ID`
  - `ALB_CONTROLLER_ROLE_NAME` (nome do Role IAM para o ALB Controller)

## 1) IAM – Roles e Policies (IRSA)

### 1.1 – ALB Controller
Crie um **IAM Role** para o ServiceAccount `kube-system/aws-load-balancer-controller` com a policy:
`iam-policies/alb-controller-policy.json`

Anexe o ARN do role na `serviceaccount.yaml` (já com placeholder).

### 1.2 – Segredos (aplicação)
Crie um **IAM Role** para o `ServiceAccount app-sa` (namespace `app`/`app-<env>`) com a policy:
`iam-policies/irsa-secretsmanager-policy.json`
- Ajuste o *Resource* para os caminhos de segredo que você deseja permitir.
- Este role será referenciado no `SecretStore` via `serviceAccountRef` (já configurado).

## 2) Instalação
```bash
export AWS_REGION=us-east-1
export CLUSTER_NAME=my-eks
export VPC_ID=vpc-xxxxxxxx
export ACCOUNT_ID=123456789012
export ALB_CONTROLLER_ROLE_NAME=eks-ALB-Controller-Role

# (opcional) Carimbar placeholders em YAMLs
./ops/patch_addons_placeholders.sh "$ACCOUNT_ID" "$AWS_REGION" "$CLUSTER_NAME" "$VPC_ID" "$ALB_CONTROLLER_ROLE_NAME"

# Instalar add-ons
chmod +x ops/install_addons.sh
./ops/install_addons.sh
```

## 3) Verificações rápidas
```bash
kubectl -n kube-system get deploy aws-load-balancer-controller
kubectl -n external-secrets get pods
kubectl -n argocd get svc argocd-server   # se instalou Argo CD
```

## 4) Próximos passos
- Configure seus **Ingress** com hosts/dominios e, em produção, **TLS/ACM**.
- Aplique `SecretStore` e `ExternalSecret` e verifique a criação do Secret materializado.
- (Opcional) Suba as `Application` do Argo CD que apontam para `deploy/overlays/*`.
