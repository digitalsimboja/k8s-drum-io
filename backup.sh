#!/usr/bin/env bash
# backup.sh - Create a named Velero backup on the Primary cluster.
# Usage: ./backup.sh [backup-name]
#   backup-name defaults to: full-backup-YYYYMMDD-HHMMSS
set -euo pipefail

PRIMARY_CONTEXT="k8s-primary"
NAMESPACE="production"
BACKUP_NAME="${1:-full-backup-$(date +%Y%m%d-%H%M%S)}"

echo "=== Velero Backup: ${BACKUP_NAME} ==="

echo "Switching to primary cluster context..."
kubectl config use-context "${PRIMARY_CONTEXT}"

echo "Verifying Velero is healthy..."
velero backup-location get || {
  echo "ERROR: Velero backup location not available. Run 'task install-velero' first."
  exit 1
}

echo "Creating backup (namespaces: ${NAMESPACE})..."
velero backup create "${BACKUP_NAME}" \
  --include-namespaces "${NAMESPACE}" \
  --wait

echo ""
echo "=== Backup status ==="
velero backup describe "${BACKUP_NAME}"

echo ""
echo "=== All available backups ==="
velero backup get
