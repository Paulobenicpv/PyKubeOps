# Runbook – Custos

## Rápido
- Avalie custos por namespace/workload com Kubecost.
- Habilite **Cluster Autoscaler** e configure node groups heterogêneos (grupos Spot + On-Demand).

## Spot Instances
- Configure node groups com `capacityType=SPOT` e **taints** (ex.: `spot=true:NoSchedule`).
- Aplique tolerations nos Deployments aptos a interrupção.

## Requests/Limits
- Ajuste com base em métricas reais (Prom/Grafana) e testes de carga k6.
