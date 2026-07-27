## What & why

<!-- One paragraph. What does this change, and what problem does it solve? -->

## Linked work item

<!-- AB#____  — a meaningful item, not a tick-box. -->

## Checklist

- [ ] `terraform fmt` clean (pre-commit ran)
- [ ] `terraform validate` passes
- [ ] Checkov/tfsec: no new HIGH findings, or each suppression has rule-id + reason + owner + expiry
- [ ] No secret in code, YAML, or plan output
- [ ] Idempotent: a second `apply` is a no-op
- [ ] README / ADR updated if this changes a design decision

## Blast radius

<!-- What is the worst case if this is wrong? Which environments does it touch? -->
