# ETAPA 9 – Operação & Governança

## Componentes
- **SLO/SLI**: regras de recording + alertas (Prometheus/Alertmanager)
- **Backups**: Velero (S3 + IAM/IRSA) com schedules (diário/semanal)
- **Cluster Autoscaler**: auto-discovery para EKS nodegroups
- **Custos (opcional)**: Kubecost
- **Runbooks**: incidentes, backups/restore, custos

## 1) SLO/SLI & Alertas
```bash
kubectl -n monitoring apply -f deploy/platform/operations/prometheus/sli-slo-recording-rules.yaml
kubectl -n monitoring apply -f deploy/platform/operations/prometheus/slo-alerts.yaml
# (Opcional) Alertmanager config:
kubectl -n monitoring apply -f deploy/platform/operations/alertmanager/alertmanager-config.example.yaml
```
Ajuste metas (ex.: 99.9%) e thresholds conforme seu negócio.

## 2) Backups – Velero (S3)
Pré-requisitos:
- Bucket S3 (ex.: `my-eks-backups`) com versionamento.
- IAM Role para Velero (`VELERO_ROLE_NAME`) com a **policy** `iam-policies/velero-s3-policy.json` (substitua `${VELERO_BUCKET_ARN}`).
Instalação:
```bash
export AWS_REGION=us-east-1
export VELERO_BUCKET=my-eks-backups
export ACCOUNT_ID=123456789012
export VELERO_ROLE_NAME=eks-velero-role
./ops/install_velero.sh
```
Testar backup/restore:
```bash
./ops/test_backup_restore.sh app-dev
```

## 3) Cluster Autoscaler
Crie o IAM Role `CA_ROLE_NAME` com a policy `iam-policies/cluster-autoscaler-policy.json` e trust OIDC para SA `kube-system:cluster-autoscaler`.
```bash
export AWS_REGION=us-east-1
export CLUSTER_NAME=my-eks
export ACCOUNT_ID=123456789012
export CA_ROLE_NAME=eks-cluster-autoscaler-role
./ops/install_cluster_autoscaler.sh
```
Garanta **nodegroups** distintos (on-demand e spot) e use **taints/tolerations** para workloads tolerantes a interrupção.

## 4) Custos (opcional) – Kubecost
```bash
./ops/install_kubecost.sh
```
Exponha o serviço via Service/Ingress e integre com métricas do Prometheus para relatórios.

## 5) Runbooks
- `ops/runbooks_incidentes.md`
- `ops/runbooks_backup_restore.md`
- `ops/runbooks_custos.md`

## Recomendações finais
- Faça **DR drills**: restaure backups em ambiente de teste.
- Revise **SLO/SLI** trimestralmente.
- Acompanhe **error budget** para ajustar ritmo de mudanças.
- Monitore **custo por namespace** e otimize nós com **Cluster Autoscaler + Spot**.
