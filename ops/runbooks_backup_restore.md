# Runbook – Backups & Restore (Velero)

## Backups
- Schedules aplicados: `velero schedule get`
- Backup manual: `velero backup create manual-$(date +%s) --include-namespaces app-prod`

## Restore
- Listar backups: `velero backup get`
- Restaurar: `velero restore create --from-backup <nome>`
- Validar objetos restaurados (Deployments, Secrets, PVCs).

## Dicas
- Mantenha bucket S3 com versionamento.
- Teste restore regularmente em namespace de teste.
