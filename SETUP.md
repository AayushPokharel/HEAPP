# HEAPP Platform — Setup Runbook

One Azure subscription, one Azure DevOps organization + project, one repo per student. Students
download the ZIP from the public GitHub mirror and push it into their own repo in your project.
Every student deploys into their **own** resource group, and nothing collides.

How collision-freedom works: a required `student` variable is folded into the resource group name
(the only subscription-unique name) and into the storage/key-vault names (the only globally-unique
ones). Everything else lives inside the student's own resource group, so identical names are fine.
**The pipeline derives `student` from the repo name automatically** — unique within your project —
so students configure nothing for pipeline runs.

---

## Part A — Instructor, once

### A1. Create the Terraform state backend
The pipelines expect `rg-heapp-tfstate` / `heapptfstate` / `tfstate`. Nothing can create the state
store from inside Terraform, so run this once:
```bash
az login
az account set --subscription "<class-subscription>"
BACKEND_SA=heapptfstate ./scripts/bootstrap-backend.sh   # override BACKEND_SA if the name is taken
```
Each student gets an isolated **state key** (`heapp-<student>-<env>.tfstate`) inside the one shared
container — no per-student storage account needed.

### A2. Identity — one service connection for the class (no static secrets)
Create an Entra app registration with **Workload Identity Federation (OIDC)** and add an Azure
DevOps service connection named exactly **`heapp-azure`**. Grant its app registration **Contributor
at the subscription scope** — it must create each student's resource group *and* read the tfstate
storage keys. In the service connection's security, **grant access to all pipelines in the project**
so every student's pipeline can use it. (The pipeline templates already export `ARM_USE_OIDC=true`
+ `ARM_OIDC_TOKEN` — nothing sensitive lives in the YAML.)

> Trade-off to say out loud in class: one shared SP at subscription scope means a student *could*
> touch another student's RG. That is acceptable for a lab; the least-privilege version is one SP
> per student scoped to their own RG, which is more setup than a class usually wants.

### A3. Environments + the real prod gate
A push to `main` cannot pass the `environment` parameter, so merges auto-apply **dev**; `test`/`prod`
run only from a manual pipeline run. Create project environments `heapp-dev`, `heapp-test`,
`heapp-prod` and put an **approval check on `heapp-prod`** — otherwise a manual prod run applies
unattended. Environments are project-scoped, so all students share them; your one approval on
`heapp-prod` gates everyone (usually what you want).

### A4. Publish the public GitHub mirror
Push this repo to your public GitHub. Students will download the ZIP from there. Nothing in the repo
is student-specific, so the same ZIP serves everyone.

---

## Part B — Per student (put this in the handout)

### B1. Get the code into your own repo
1. In the Azure DevOps project, create a new **empty** repo named with your handle,
   e.g. `heapp-<yourname>` (this name becomes your isolation id — keep it lowercase letters/digits).
2. Download the ZIP from the public GitHub mirror, unzip, and push it to your repo:
```bash
cd heapp-platform
git init -b main
git add .
git commit -S -m "Initial import of HEAPP scaffold"   # -S = signed (Section 1 rule)
git remote add origin https://dev.azure.com/<org>/<project>/_git/heapp-<yourname>
git push -u origin main
```

### B2. Lab 0 — preflight + hooks
```bash
git config user.email you@example.com
git config commit.gpgsign true
./scripts/preflight.sh                       # must exit 0
pip install pre-commit detect-secrets
detect-secrets scan > .secrets.baseline      # replaces the REGENERATE-ME placeholder
pre-commit install
```

### B3. Create your pipelines (names matter)
In the project, create three YAML pipelines from your repo and name them exactly:
- `heapp-platform-build-validation` -> `pipelines/build-validation.yml`
- `heapp-terraform` -> `pipelines/terraform.yml`
- `heapp-web` -> `pipelines/heapp-web.yml`
(The branch-policy script looks up the first name literally.)

### B4. Lab 1 — branch policies
```bash
az devops configure --defaults organization=https://dev.azure.com/<org> project=<project>
./scripts/setup-branch-policies.sh heapp-<yourname>
```
Defaults are solo-friendly (1 reviewer, self-approve allowed) so you can actually merge. To feel the
real gate, pair up and review each other's PRs, or run `MIN_APPROVERS=2 CREATOR_VOTE=false ...`.

### B5. Deploy — via the pipeline (preferred)
Open a PR, let build validation pass, merge to `main`. The `heapp-terraform` pipeline plans and
applies **dev** into `rg-heapp-<yourname>-dev-eus`. You set nothing — `student` comes from your repo
name. For `test`/`prod`, run the pipeline manually and pick the environment (prod waits for the
instructor's approval).

### B6. Deploy — locally (for iterating inside a lab)
```bash
export TF_VAR_student=<yourname>          # same value as your repo name
export TF_VAR_windows_admin_password='<a-strong-password>'   # never commit this
terraform -chdir=infra init \
  -backend-config="resource_group_name=rg-heapp-tfstate" \
  -backend-config="storage_account_name=heapptfstate" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=heapp-<yourname>-dev.tfstate"
terraform -chdir=infra plan  -var-file=environments/dev.tfvars
terraform -chdir=infra apply -var-file=environments/dev.tfvars
```

### B7. Tear down at end of day (the "Costed" rule)
```bash
terraform -chdir=infra destroy -var-file=environments/dev.tfvars
```

---

## Part C — What is intentionally left as a later-lab TODO

- `pipelines/heapp-web.yml` references a `heapp-prod-secrets` variable group that is **commented
  out** (an undefined group makes a pipeline fail to load). Create the group and uncomment in Lab 5.
- `pipelines/templates/security-scan.yml`: SonarQube and OWASP Dependency-Check are **commented
  out** with `TODO(lab5)`. Sonar needs a SonarQube server, the `sq-heapp` connection, and a real
  `dotnet build` between Prepare and Analyze in the same job; Dependency-Check needs its CLI
  installed on the agent. The infra-change gate, Checkov, and the SBOM run out of the box.
- `CODEOWNERS` is **not enforced by Azure Repos** (GitHub-only). Governance is via branch policy
  "Automatically included reviewers"; for a shared team repo, translate each line, e.g.:
  ```bash
  REPO_ID=$(az repos show --repository <repo> --query id -o tsv)
  az repos policy required-reviewer create --repository-id "$REPO_ID" --branch main \
    --blocking true --enabled true --message "Platform team owns pipelines" \
    --required-reviewer-ids "<group-id>" --path-filter "/pipelines/*"
  ```

## Part D — Governance smoke test (prove it bites)
After B1–B4, open a PR that deliberately violates a policy (unresolved comment, failing build
validation, unsigned commit) and confirm the Complete button stays blocked. Then push a fake secret
and confirm server-side scanning catches what a local `--no-verify` would have let through.
