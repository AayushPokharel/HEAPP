#!/usr/bin/env bash
# setup-branch-policies.sh — Lab 1. Apply branch policies to main via az cli.
# Run AFTER: az devops configure --defaults organization=<org> project=<project>
#
# SOLO vs TEAM:
#   Each student is alone in their own repo, so the strict "2 reviewers, no self-approve" rule
#   would make it IMPOSSIBLE to ever merge a PR. The defaults below are solo-friendly so the gate
#   is still demonstrable (1 reviewer, creator vote counts). Everything else (build validation,
#   comment resolution, linear history, signed commits via preflight) works fine solo.
#
#   For a shared team repo, run:  MIN_APPROVERS=2 CREATOR_VOTE=false ./setup-branch-policies.sh
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"

REPO="${1:-heapp-platform}"
BRANCH="main"
MIN_APPROVERS="${MIN_APPROVERS:-1}"
CREATOR_VOTE="${CREATOR_VOTE:-true}"

head1 "Resolving repo id for $REPO"
REPO_ID="$(az repos show --repository "$REPO" --query id -o tsv)"
pass "repo id: $REPO_ID"

head1 "Minimum reviewers (${MIN_APPROVERS}), creator-vote-counts=${CREATOR_VOTE}"
az repos policy approver-count create \
  --repository-id "$REPO_ID" --branch "$BRANCH" \
  --blocking true --enabled true \
  --minimum-approver-count "$MIN_APPROVERS" \
  --creator-vote-counts "$CREATOR_VOTE" \
  --reset-on-source-push true \
  --allow-downvotes false >/dev/null
pass "min reviewers=${MIN_APPROVERS}; creator-vote-counts=${CREATOR_VOTE}; votes reset on push"
info "team mode: MIN_APPROVERS=2 CREATOR_VOTE=false ./setup-branch-policies.sh"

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
  warn "pipeline 'heapp-platform-build-validation' not found — create it first (pipelines/build-validation.yml) with that exact name"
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
