# 1. Record architecture decisions

Date: 2026-01-15
Status: Accepted

## Context
Decisions made during the HEAPP modernization need to be discoverable eighteen months later,
when someone asks "why is it like this?" Chat threads and memories do not survive staff turnover.

## Decision
We record significant architecture decisions as ADRs in `docs/adr/`, reviewed via PR like code.
One file per decision, append-only, numbered.

## Consequences
Every non-obvious choice (e.g. keeping a component off Kubernetes) has a durable, reviewed answer.
