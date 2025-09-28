# ETAPA 8 – Performance & Resiliência

Inclui:
- **Prometheus Adapter** → métricas customizadas (`http_requests_per_second`) disponíveis no API `custom.metrics.k8s.io`
- **HPA v2 por RPS** → `hpa-custom.yaml` por ambiente ajustando réplicas entre 2 e 20 (alvo: 5 RPS/pod por padrão)
- **Argo Rollouts (blue/green)** → Rollout, `activeService` e `previewService`, promoção manual
- **Testes de carga** com **k6** → scripts `perf/k6-smoke.js` e `perf/k6-load.js` + workflow `perf-k6.yml`

## 1) Instalar Prometheus Adapter
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm upgrade --install prometheus-adapter prometheus-community/prometheus-adapter   -n monitoring   -f deploy/platform/autoscaling/prometheus-adapter/values.yaml
```

> Requer Prometheus acessível em `kube-prometheus-stack-prometheus.monitoring.svc.cluster.local:9090` (como configurado na ETAPA 6).  
> A app deve expor `/metrics` com `http_requests_total` (veja exemplo comentado no `app/main.py`).

## 2) HPA por RPS
Os overlays `dev/hml/prod` possuem `hpa-custom.yaml`. Ajuste `averageValue` (RPS por Pod) conforme sua meta.
```bash
kubectl -n app-dev apply -f deploy/overlays/dev/hpa-custom.yaml
kubectl -n app-dev get hpa
```

## 3) Argo Rollouts (blue/green)
Instale o controller:
```bash
./ops/install_rollouts.sh
```
Aplique o `rollout-bluegreen.yaml` do seu ambiente (substitui o Deployment padrão). Promova via plugin kubectl:
```bash
kubectl argo rollouts --help  # instale o plugin argo-rollouts se necessário
kubectl argo rollouts -n app-dev get rollout app
kubectl argo rollouts -n app-dev promote app
```
> O ALB apontará para `app-active`. O `preview` fica em `app-preview`.  
> Ajuste Ingress se quiser expor `preview` em um host dedicado.

## 4) Testes de carga (k6)
Local:
```bash
docker run --rm -e BASE_URL=http://localhost:8080 -v "$PWD:/work" -w /work grafana/k6:latest run perf/k6-smoke.js
```
Pipeline:
- Acesse **Actions → Performance (k6)** e informe `base_url` (ex.: `https://app.dev.seudominio.com`).
- O workflow executa `smoke` e, em seguida, `load` com thresholds (P95 < 500ms, erros < 2%).

## 5) Recomendações
- Considere **VPA** (Vertical Pod Autoscaler) em `off` para _recommendations_.
- Ajuste `requests/limits` a partir de métricas (ETAPA 6) e testes k6.
- Para canary avançado e split de tráfego no ALB, usar Nginx/Gateway API ou service mesh.
