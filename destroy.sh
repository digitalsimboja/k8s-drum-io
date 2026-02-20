#!/usr/bin/env bash
# destroy.sh - Tear down all cloud resources via Terraform.
# Requires explicit confirmation to prevent accidental destruction.
set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="${SCRIPT_DIR}/terraform"

echo -e "${RED}============================================================${NC}"
echo -e "${RED}  WARNING: DESTRUCTIVE OPERATION${NC}"
echo -e "${RED}============================================================${NC}"
echo -e "${YELLOW}This will permanently destroy:${NC}"
echo "  • Primary Kubernetes cluster (k8s-primary / LON1)"
echo "  • DR Kubernetes cluster (k8s-dr / NYC1)"
echo "  • Object Store bucket (drm-velero-bkp) and ALL backups"
echo "  • All associated networking and load balancers"
echo ""
echo -e "${YELLOW}This action CANNOT be undone.${NC}"
echo ""

read -r -p "Type the word 'destroy' to confirm: " confirm
if [[ "${confirm}" != "destroy" ]]; then
  echo "Aborted. No resources were modified."
  exit 0
fi

echo ""
echo "=== Destroying all resources via Terraform ==="

if [[ ! -d "${TERRAFORM_DIR}" ]]; then
  echo "ERROR: terraform/ directory not found at ${TERRAFORM_DIR}"
  exit 1
fi

cd "${TERRAFORM_DIR}"
terraform destroy --auto-approve

echo ""
echo "=== Cleanup complete. All resources destroyed. ==="
