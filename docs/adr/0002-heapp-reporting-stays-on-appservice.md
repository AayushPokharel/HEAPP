# 7. HEAPP reporting stays on App Service

Date: 2026-02-03
Status: Accepted

## Context
The program moves heapp-web and heapp-api to AKS. The reporting component runs four times a day
and has flat, predictable load.

## Decision
heapp-reporting stays on App Service for the duration of the program. It is not containerized
into the cluster.

## Consequences
- On AKS it would be an idle pod plus a share of cluster operational surface, for no benefit.
- The estate is deliberately mixed (AKS + App Service + VMs). That mix is the realistic target,
  not an inconsistency to be "fixed".
- Revisit only if reporting's load profile changes materially.
