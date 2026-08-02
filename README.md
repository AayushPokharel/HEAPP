# heapp-platform

The platform repository for the **Enterprise Azure DevSecOps Modernization** program
(DevOps & Cloud Track). This is the repo you clone on day one and carry through every lab.

## **HEAPP** is our case study

A field-services platform in the state most enterprises are actually in: an ASP.NET monolith on
IIS, a Node.js reporting service on a Linux VM, SQL Server on a VM, and infrastructure built by
click-ops. Over the program you bring the whole estate under control. Nothing here is a throwaway
lab: Section 3 refactors what Section 2 built, Section 9 orchestrates what Section 7 containerized.

## How this repo is meant to be used

> This is a **scaffold, not a solution.**

It gives you the boring, non-teaching parts for free: repo hygiene, backend templates, pipeline
templates, and the *contracts* (variable/output interfaces) for each module, and leaves the parts
you are here to learn as `# TODO(labN)` markers. You fill those in during the labs.

```
heapp-platform
├── scripts/
│   ├── preflight.sh              # Lab 0 — verify tools, versions, access
│   ├── bootstrap-backend.sh      # instructor one-time — create the TF state backend
│   ├── setup-branch-policies.sh  # Lab 1 — branch policies as code
│   └── lib/common.sh
├── infra/
│   ├── *.tf                      # network, compute, data, locals, variables, outputs, versions
│   └── environments/
│       ├── dev.tfvars  test.tfvars  prod.tfvars
│       └── student.auto.tfvars.example
├── pipelines/
│   ├── build-validation.yml
│   ├── terraform.yml
│   ├── heapp-web.yml
│   └── templates/
├── app/heapp-web/               # (added in later labs)
└── docs/adr/
```

## Per-student isolation (read this first)

Everyone shares one subscription and one Azure DevOps project, but each student works in their own
repo. A single required variable, **`student`**, keeps every student's resources from colliding:

- It is folded into the resource-group name (`rg-heapp-<student>-<env>-eus`) and into the globally
  unique storage account / key vault names.
- **In the pipeline it is derived automatically from your repo name** — you set nothing.
- **For local `terraform` runs**, provide it yourself:
  `export TF_VAR_student=<your-id>` or `cp infra/environments/student.auto.tfvars.example
  infra/environments/student.auto.tfvars` and edit it. (Use the same value as your repo name so
  local and pipeline runs manage the same resources.)

Terraform creates your resource group for you; you do not need one pre-created.

## First run

```bash
./scripts/preflight.sh        # Lab 0 — verifies every tool, version, and permission
detect-secrets scan > .secrets.baseline   # replace the placeholder baseline
pre-commit install            # wire the local hooks
```

If `preflight.sh` does not exit `0`, stop and fix it. Every later lab compounds on this one.

## The rules every lab is graded against

| Rule            | At the keyboard                                                                               |
| --------------- | --------------------------------------------------------------------------------------------- |
| Identity first  | No static credentials. Managed Identity / Workload Identity / OIDC, or justify it in writing. |
| Least privilege | Every role assignment you make, you can explain the scope of.                                 |
| Idempotent      | Run it twice. If the second run is not a no-op, it is not finished.                           |
| Observable      | If you deploy it, it emits metrics and logs (from the Observability sections on).             |
| Costed          | Tagged, right-sized, stopped at end of day. Dev clusters do not run overnight.                |
| Documented      | Every deliverable ships with a README explaining the design, not the steps.                   |

See **SETUP.md** for the full instructor + student runbook.
