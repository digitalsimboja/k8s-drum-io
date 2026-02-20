#!/usr/bin/env bash
# bootstrap.sh - Pre-flight checks before running 'task setup-all'
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()   { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
fail() { echo -e "${RED}✗${NC} $1"; ERRORS=$((ERRORS + 1)); }

ERRORS=0

echo "=== k8s-drum-io DR Bootstrap Pre-flight Checks ==="
echo ""

# ---- 1. .env file ----
if [[ ! -f ".env" ]]; then
  fail ".env file not found. Copy .env.example to .env and fill in values."
else
  ok ".env file present"
  # shellcheck disable=SC1091
  set -a; source .env; set +a
fi

# ---- 2. Required environment variables ----
echo ""
echo "Checking required environment variables..."
REQUIRED_VARS=(CIVO_TOKEN OBJECT_STORE_ACCESS_KEY OBJECT_STORE_SECRET_KEY)
for var in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    fail "Missing env var: $var"
  else
    ok "$var is set"
  fi
done

# ---- 3. Required CLI tools ----
echo ""
echo "Checking required tools..."
REQUIRED_TOOLS=(kubectl helm civo velero argocd kubeseal terraform task)
for tool in "${REQUIRED_TOOLS[@]}"; do
  if command -v "$tool" &>/dev/null; then
    ok "$tool ($(${tool} version --client --short 2>/dev/null | head -1 || echo 'found'))"
  else
    fail "$tool not found — run 'devbox shell' to enter the project environment"
  fi
done

# ---- 4. Cluster context check ----
echo ""
echo "Checking kubeconfig contexts..."
for ctx in k8s-primary k8s-dr; do
  if kubectl config get-contexts "$ctx" &>/dev/null 2>&1; then
    ok "Context '$ctx' exists"
  else
    warn "Context '$ctx' not found — run 'task merge-kubeconfigs' after provisioning"
  fi
done

# ---- 5. Terraform directory ----
echo ""
echo "Checking terraform directory..."
if [[ -d "terraform" ]]; then
  ok "terraform/ directory found"
else
  fail "terraform/ directory missing — Terraform configuration required before provisioning"
fi

# ---- Summary ----
echo ""
if [[ $ERRORS -eq 0 ]]; then
  echo -e "${GREEN}=== All checks passed. Run 'task setup-all' to provision. ===${NC}"
else
  echo -e "${RED}=== $ERRORS check(s) failed. Fix the issues above before proceeding. ===${NC}"
  exit 1
fi
