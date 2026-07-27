#!/usr/bin/env bash
# preflight.sh — Lab 0. Verify every tool, version, and permission the program needs.
# Exit 0 only if the environment is ready. Do not "fix it later".
set -uo pipefail
cd "$(dirname "$0")/.."
source scripts/lib/common.sh

FAILS=0; WARNS=0

# min versions the program assumes
declare -A MIN=(
  [az]="2.60.0" [terraform]="1.7.0" [ansible]="2.15.0" [docker]="24.0.0"
  [kubectl]="1.29.0" [helm]="3.14.0" [git]="2.40.0"
)

check_tool() {
  local bin="$1" min="$2" ver
  if ! command -v "$bin" >/dev/null 2>&1; then
    fail "$bin not found (need >= $min)"; return
  fi
  ver="$($3 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  if [[ -z "$ver" ]]; then warn "$bin present, version unreadable"; return; fi
  if ver_ge "$ver" "$min"; then pass "$bin $ver (>= $min)"; else fail "$bin $ver is older than $min"; fi
}

head1 "Core toolchain"
check_tool az        "${MIN[az]}"        "az version --output tsv --query '\"azure-cli\"'"
check_tool terraform "${MIN[terraform]}" "terraform version"
check_tool ansible   "${MIN[ansible]}"   "ansible --version"
check_tool docker    "${MIN[docker]}"    "docker --version"
check_tool kubectl   "${MIN[kubectl]}"   "kubectl version --client -o json"
check_tool helm      "${MIN[helm]}"      "helm version --short"
check_tool git       "${MIN[git]}"       "git --version"

head1 "Security & quality tooling"
for t in checkov tfsec trivy pre-commit; do
  command -v "$t" >/dev/null 2>&1 && pass "$t present" || warn "$t missing (needed from Section 3/5)"
done

head1 "Docker engine"
if docker info >/dev/null 2>&1; then pass "docker daemon reachable"
else fail "docker daemon not reachable (start Docker Desktop / dockerd)"; fi

head1 "Azure access"
if az account show >/dev/null 2>&1; then
  SUB="$(az account show --query name -o tsv)"
  pass "az logged in — subscription: $SUB"
  RG="rg-heapp-${USER:-student}"
  if az group show -n "$RG" >/dev/null 2>&1; then
    pass "resource group $RG exists"
    # can we create+delete in it? (dry-run-ish: create a tag then remove)
    if az group update -n "$RG" --tags preflight=ok >/dev/null 2>&1; then
      pass "write access to $RG confirmed"
      az group update -n "$RG" --tags >/dev/null 2>&1 || true
    else
      fail "no write access to $RG — check your RBAC role assignment"
    fi
  else
    warn "resource group $RG not found — ask your instructor to assign one"
  fi
else
  fail "not logged in — run: az login"
fi

head1 "Git identity & signing"
git config user.email >/dev/null 2>&1 && pass "git user.email set: $(git config user.email)" \
  || fail "git user.email not set"
if git config commit.gpgsign | grep -qi true 2>/dev/null; then pass "commit signing enabled"
else warn "commit signing not enabled (Section 1 requires signed commits)"; fi

# ---- verdict ----
head1 "Result"
if [[ $FAILS -eq 0 ]]; then
  printf "  ${GRN}READY${RST} — %s warning(s). You may start Lab 1.\n\n" "$WARNS"
  exit 0
else
  printf "  ${RED}NOT READY${RST} — %s failure(s), %s warning(s). Fix the ✗ items above.\n\n" "$FAILS" "$WARNS"
  exit 1
fi
