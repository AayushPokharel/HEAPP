#!/usr/bin/env bash
# preflight.sh — Lab 0. Verify every tool, version, and permission the program needs.
# Exit 0 only if the environment is ready. Do not "fix it later".
set -uo pipefail
cd "$(dirname "$0")/.."
source scripts/lib/common.sh

FAILS=0; WARNS=0

# min versions the program assumes (terraform floor matches infra/versions.tf: >= 1.9.0)
declare -A MIN=(
  [az]="2.60.0" [terraform]="1.9.0" [ansible]="2.15.0" [docker]="24.0.0"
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
  # In the per-student model Terraform creates your OWN resource group (rg-heapp-<student>-<env>-eus),
  # so you do not need a pre-existing one — you just need to be able to create resources.
  if [[ -n "${TF_VAR_student:-}" ]]; then
    pass "TF_VAR_student set: ${TF_VAR_student} (local runs -> rg-heapp-${TF_VAR_student}-<env>-eus)"
  else
    warn "TF_VAR_student not set — required for LOCAL terraform runs. e.g. export TF_VAR_student=<your-id>"
    warn "(In the pipeline it is derived from your repo name automatically — nothing to set there.)"
  fi
  if az group list -o none >/dev/null 2>&1; then
    pass "can list resource groups in the subscription"
  else
    warn "cannot list resource groups — check your access / service connection scope"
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
  printf "  ${RED}NOT READY${RST} — %s failure(s), %s warning(s). Fix the failed items above.\n\n" "$FAILS" "$WARNS"
  exit 1
fi
