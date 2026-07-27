#!/usr/bin/env bash
# setup-branch-policies.sh — Lab 1. Apply branch policies to main via az cli.
# Run AFTER: az devops configure --defaults organization=<org> project=<project>
# This is here so you can see the policy-as-commands. In the lab you may also click through the UI once.
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"

REPO="${1:-heapp-platform}"
BRANCH="main"

head1 "Resolving repo id for $REPO"
REPO_ID="$(az repos show --repository "$REPO" --query id -o tsv)"
pass "repo id: $REPO_ID"

head1 "Minimum reviewers (2), no self-approval"
az repos policy approver-count create \
  --repository-id "$REPO_ID" --branch "$BRANCH" \
  --blocking true --enabled true \
  --minimum-approver-count 2 \
  --creator-vote-counts false \
  --reset-on-source-push true \
  --allow-downvotes false >/dev/null
pass "2 reviewers required; author cannot approve own PR; votes reset on push"

head1 "Build validation (with expiry)"
PIPELINE_ID="$(az pipelines show --name 'heapp-platform-build-validation' --query id -o tsv 2>/dev/null || echo '')"
if [[ -n "$PIPELINE_ID" ]]; then
  az repos policy build create \
    --repository-id "$REPO_ID" --branch "$BRANCH" \
    --blocking true --enabled true \
    --build-definition-id "$PIPELINE_ID" \
    --valid-duration 720 \
    --display-name "Build validation" \
    --manual-queue-only false --queue-on-source-update-only true >/dev/null
  pass "build validation wired (12h validity window)"
else
  warn "build-validation pipeline not found — create it first (pipelines/build-validation.yml)"
fi

head1 "Comment resolution + linear history + squash-only"
az repos policy comment-required create --repository-id "$REPO_ID" --branch "$BRANCH" \
  --blocking true --enabled true >/dev/null && pass "all comments must be resolved"
az repos policy merge-strategy create --repository-id "$REPO_ID" --branch "$BRANCH" \
  --blocking true --enabled true \
  --allow-squash true --allow-rebase false --allow-no-fast-forward false --allow-rebase-merge false >/dev/null \
  && pass "squash-only merge (linear history)"

printf "\n${GRN}Branch policies applied to %s.${RST}\n" "$BRANCH"
printf "${DIM}Now open a PR that violates one of these and watch it get blocked (Lab 1, task 6).${RST}\n"
