# SDD Navigator Infrastructure

Helm and Ansible tooling to deploy a three-tier application stack on Kubernetes: a **frontend** service, an **API** service, and a **PostgreSQL** database, exposed through Ingress.

## Architecture

| Tier | Component | Role |
|------|-----------|------|
| Presentation | Frontend | Serves the user-facing UI |
| Application | API | Application backend |
| Data | PostgreSQL | Persistent relational store |

The umbrella chart `charts/sdd-navigator` packages the frontend and API subcharts and pulls **Bitnami PostgreSQL** (`oci://registry-1.docker.io/bitnamicharts`, chart version `15.5.22`) as a dependency.

## Render charts locally

```bash
helm dependency update charts/sdd-navigator
helm template sdd-navigator charts/sdd-navigator \
  --set api.database.user=<user> \
  --set api.database.password=<password> \
  --set api.database.name=<database> \
  --set api.config.databaseHost=sdd-navigator-postgresql \
  --set postgresql.auth.username=<user> \
  --set postgresql.auth.password=<password> \
  --set postgresql.auth.database=<database> \
  --set ingress.host=<hostname>
```

## Deploy with Ansible

Required environment variables: `SDD_DB_USER`, `SDD_DB_PASSWORD`, `SDD_DB_NAME`.

```bash
ansible-playbook -i ansible/inventory/local.yml ansible/playbook.yml
```

The playbook creates the namespace and database secret (if missing), installs/upgrades the Helm release, waits for pods to become Ready, then runs post-deploy validation checks.

## Continuous Integration

GitHub Actions workflow [`.github/workflows/infra-ci.yml`](.github/workflows/infra-ci.yml) runs `helm lint`, `helm template` + kubeconform, `ansible-lint`, `yamllint`, and a `@req` traceability check.

| Branch | Result | Run |
|--------|--------|-----|
| `main` | Passing | https://github.com/p1xolinux/test-sandbox-/actions/runs/30152636695 |
| `demo/violation` | Failing | https://github.com/p1xolinux/test-sandbox-/actions/runs/30152716927 |
