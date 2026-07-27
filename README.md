# heapp-platform

The platform repository for the **Enterprise Azure DevSecOps Modernization** program
(DevOps & Cloud Track). This is the repo you clone on day one and carry through every lab.

## **HEAPP** is our case study

## How this repo is meant to be used

>This is a **scaffold, not a solution.** 

It gives you the boring, non-teaching parts for free.

repo hygiene, backend templates, pipeline templates, and the *contracts* (variable/output interfaces) for each module and leaves the parts you are here to learn as `# TODO(labN)` markers. 

You fill those in during the labs.

```
HEAPP
├── scripts/
├── infra/
│   ├── modules/
│   │   ├── networking/ 
│   │   ├── keyvault/
│   │   ├── compute/
│   │   └── web-app/
│   └── envs/
│       ├── dev/
│       └── prod/
├── pipelines/
│   ├── build-validation.yml
│   ├── heapp-web.yml
│   └── templates/
├── app/heapp-web/
└── docs/adr/
```

## First run

```bash
./scripts/preflight.sh        # Lab 0 — verifies every tool, version, and permission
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
