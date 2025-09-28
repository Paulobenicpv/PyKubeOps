# Kubernetes + Python (FastAPI) Starter

Projeto completo para subir uma API Python (FastAPI) em Kubernetes com Kustomize, probes, HPA e CI (GitHub Actions). Padrão pensado para EKS/ALB, mas funciona em qualquer cluster.

## Como rodar local
```bash
python -m venv .venv && . .venv/bin/activate
pip install -r app/requirements.txt
uvicorn app.main:app --reload --port 8080
# endpoints: /, /healthz, /livez, /readyz
```

## Build da imagem
```bash
make build TAG=dev
make push  TAG=dev REGISTRY=ghcr.io/<seu-usuario>
```

## Deploy (Kustomize)
Certifique-se de que seu `kubectl` aponta para o cluster:
```bash
make dev   # usa deploy/overlays/dev
make hml
make prod
```

## Estrutura
- `app/` código FastAPI
- `deploy/base` manifests base (namespace, deployment, service, ingress, hpa, pdb, networkpolicy, rbac, configmap, secret example)
- `deploy/overlays/*` ajustes por ambiente (host, tag, env)
- `.github/workflows/ci.yml` pipeline (test, build, push, deploy dev)
- `Makefile` atalhos

## Configurações importantes
- Altere `ghcr.io/your-user` para seu registry.
- Ajuste `Ingress` conforme seu controlador (ALB/nginx/Gateway API).
- Substitua `app.dev.example.com` pelos seus domínios.
- Popule secrets reais (recomendo External Secrets + AWS Secrets Manager).
- Habilite TLS (cert-manager/ACM).

## Observabilidade & Segurança (dicas)
- Logs estruturados (JSON) + Prometheus (via sidecar/exporter).
- OPA/Kyverno para políticas (no-root, sem :latest, resources obrigatórios).
- Scan de imagens (Trivy) no CI e assinatura (cosign).

## Testes
```bash
make test
```

## Rotina de release
1. Merge em `main` dispara build+push.
2. Atualize `overlays/prod` com tag estável (ex.: 1.0.0).
3. `make prod` para promover.
