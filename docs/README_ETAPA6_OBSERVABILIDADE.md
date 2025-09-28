# ETAPA 6 – Observabilidade (Prometheus/Grafana, Logs, Tracing)

Inclui:
- **kube-prometheus-stack** (Prometheus, Alertmanager, Grafana)
- **ServiceMonitor** da aplicação (exige `/metrics`)
- **Dashboard Grafana** (FastAPI & container)
- **Alertas** (erro 5xx, latência P95, saturação CPU)
- **Logs** (opção CloudWatch/Fluent Bit ou Loki/Promtail)
- **OpenTelemetry Collector** (recebedor OTLP e export logging)

## 0) Pré-requisitos
- Helm, kubectl, cluster com permissões.
- (CloudWatch) IRSA para fluent-bit: role `eks-fluent-bit-role` com `logs:PutLogEvents`, `logs:CreateLogGroup`, etc.

## 1) Instalar
```bash
export AWS_REGION=us-east-1
export CLUSTER_NAME=my-eks
export ACCOUNT_ID=123456789012

./ops/install_observability.sh
```

## 2) Habilitar /metrics na app (opcional)
No `app/main.py`, habilite o bloco comentado de `prometheus_client`.
O `ServiceMonitor` lê de `Service: app:80` no path `/metrics`.

## 3) Acessos rápidos
- Grafana: `kubectl -n monitoring get svc grafana` (pegar EXTERNAL-IP)
  - login: admin / admin (troque a senha!)
- Prometheus: `kubectl -n monitoring get svc prometheus-operated`
- Alertmanager: `kubectl -n monitoring get svc alertmanager-operated`

## 4) Alertas/SLO
- `HighErrorRate`: 5xx > 5% por 10m
- `HighLatencyP95`: P95 > 500ms por 10m
- `ContainerSaturation`: CPU > 80% por 15m

## 5) Logs
**Opção A – CloudWatch**: exige IRSA para fluent-bit (`eks-fluent-bit-role`) e `deploy/platform/logging/fluent-bit/values.yaml`.
**Opção B – Loki**: instala Loki+Promtail (sem dependência AWS).

## 6) Tracing
Envie spans via OTLP para `otel-collector` (namespace `observability`). Por padrão exporta para `logging`; ajuste exporters conforme desejar (X-Ray, Tempo, etc.).
