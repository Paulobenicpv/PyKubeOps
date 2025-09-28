# Runbook – Incidentes

## 1. Identificação
- Verifique alertas no Alertmanager (SLO/latência/erro).
- Grafana: dashboards de app e de cluster.
- Logs (CloudWatch/Loki) para stack trace.

## 2. Mitigação
- Escalar réplicas: `kubectl scale deploy/app -n <ns> --replicas=N`
- Ativar HPA custom: confirme métricas no Prometheus Adapter.
- Rollback: `kubectl rollout undo deploy/app -n <ns>` ou `kubectl argo rollouts -n <ns> undo app`.

## 3. Comunicação
- Abrir incidente (`SEV-?`), notificar Slack/PagerDuty.
- Anotar linhas do tempo.

## 4. Pós-incidente
- RCA (causa-raiz), ações corretivas, PRs associados.
