# Runbooks rápidos

## Rollback
```bash
kubectl rollout undo deploy/app -n app
```

## Escalonar manualmente
```bash
kubectl scale deploy/app -n app --replicas=4
```

## Verificar saúde
```bash
kubectl get pods -n app
kubectl logs deploy/app -n app
kubectl describe deploy/app -n app
```

## HPA
```bash
kubectl get hpa -n app
```
