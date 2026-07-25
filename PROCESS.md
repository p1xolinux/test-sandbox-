# PROCESS.md — AI-Assisted Development Record

This document records how Cursor Agent (Composer) was used to complete, harden, and demonstrate the SDD Navigator infrastructure repository. It maps to the evaluation criteria: **Tools Used**, **Conversation Log**, **Timeline**, **Key Decisions**, **What the Developer Controlled**, **Course Corrections**, and **Self-Assessment**.

Primary session transcript: [AI lint-to-README session](92cc30f9-cfc5-4cec-9b3d-12e1ce1e4243)

---

## 1. Tools Used

| Tool / surface | How it was used |
|----------------|-----------------|
| **Cursor Agent (Composer)** | Primary coding agent for edits, diagnosis, verification, and documentation |
| **Shell** | Ran `yamllint`, `ansible-lint`, `helm`, `kubectl`, `minikube`, `ansible-playbook`, `git`, Python one-liners |
| **Read / Grep / Glob** | Inspected charts, Ansible roles, CI workflow, and failure context |
| **Write / StrReplace** | Applied targeted file changes (Helm, Ansible, CI, README, PROCESS) |
| **TodoWrite** | Tracked multi-step remediation (deploy failure, verification) |
| **Helm** | `dependency update`, `template`, `lint`, `upgrade --install`, `uninstall` |
| **Ansible** | `ansible-playbook -i ansible/inventory/local.yml ansible/playbook.yml` |
| **ansible-lint / yamllint** | Local gate checks mirroring CI |
| **kubectl / minikube** | Live cluster diagnosis (`ErrImagePull`, pod Ready, events) |
| **GitHub Actions** | Evidence of green `main` and red `demo/violation` CI runs |
| **Git** | Branching (`main`, `demo/violation`), commit history for timeline |

External CI evidence:

- Passing (`main`): https://github.com/p1xolinux/test-sandbox-/actions/runs/30152636695
- Failing (`demo/violation`): https://github.com/p1xolinux/test-sandbox-/actions/runs/30152716927

---

## 2. Conversation Log

Chronological developer → agent prompts from the recorded session (summarized; wording preserved where material):

1. **2026-07-24 12:39** — Run linters; fix yamllint (LF, Helm `found '-'`), ansible-lint (`deploy_` / `validate_` prefixes), and `check-traceability.sh` CRLF/`invalid option name`.
2. **2026-07-24 14:17** — Switch Bitnami dependency to OCI (`oci://registry-1.docker.io/bitnamicharts`) with an exact `dependencies` block (api, frontend, postgresql `15.5.22`).
3. **2026-07-24 14:57** — No app source in repo: use dummy API image (`nginx` / later unprivileged nginx); remove probes that hit `/healthcheck`.
4. **2026-07-24 15:28** — Bitnami image tag unavailable: add `--set postgresql.image.tag=latest` to Ansible Helm upgrade.
5. **2026-07-25 11:13** — Fix Ansible/Helm `context deadline exceeded`; explain root cause; verify deploy (Russian request).
6. **2026-07-25 11:15** — System: report background minikube start result.
7. **2026-07-25 11:38 / 11:59** — Introduce exactly five intentional violations for `demo/violation`.
8. **2026-07-25 12:05** — Violations landed on `main` by mistake; revert to compliant state.
9. **2026-07-25 12:11** — Fix yamllint `line too long (> 80)` via wrapping (`>-` / splits); do not touch `# @req`.
10. **2026-07-25 12:17** — helm-validate failed: `initialDelaySeconds` became string; restore integers; use `# yamllint disable-line rule:line-length`.
11. **2026-07-25 12:19** — Fix invalid yamllint CI config (`|` inside `{}`); set `run: yamllint -d relaxed .`; disable-line for long workflow lines if needed.
12. **2026-07-25 12:22** — Re-apply the five intentional violations (for violation branch).
13. **2026-07-25 12:25** — Write professional `README.md` with architecture, helm/ansible commands, Bitnami note, and exact CI links.
14. **2026-07-25 12:26** — Produce this `PROCESS.md` from AI conversation analysis.

Earlier repository scaffolding (requirements, initial charts) appears in git history on **2026-07-22** and predates this Cursor session.

---

## 3. Timeline

| When | Milestone |
|------|-----------|
| **2026-07-22** | Requirements and initial Helm/API chart commits landed in git |
| **2026-07-24 AM–PM** | Lint/compliance hardening; OCI Bitnami deps; dummy images; PostgreSQL `latest` override |
| **2026-07-25 ~11:00** | Local deploy failure analysis; umbrella image override fixed; Ansible playbook verified green on minikube |
| **2026-07-25 ~11:38–12:07** | Intentional violations applied, then reverted from `main` |
| **2026-07-25 ~12:11–12:20** | CI polish: line-length, integer probes, yamllint command syntax → [passing run on `main`](https://github.com/p1xolinux/test-sandbox-/actions/runs/30152636695) |
| **2026-07-25 ~12:22–12:23** | Violations re-applied on `demo/violation` → [failing run](https://github.com/p1xolinux/test-sandbox-/actions/runs/30152716927) (traceability) |
| **2026-07-25 ~12:25–12:26** | `README.md` and `PROCESS.md` authored |

---

## 4. Key Decisions

1. **Bitnami PostgreSQL via OCI** — Use `oci://registry-1.docker.io/bitnamicharts` (not HTTPS charts.bitnami.com) after repo fetch failures; pin chart `15.5.22`; override image tag to `latest` in Ansible when the chart’s default tag was unavailable.
2. **Dummy runtime images** — Because application source/images are not in-repo, deploy `nginxinc/nginx-unprivileged` for API/frontend so Kubernetes Ready conditions can succeed.
3. **Umbrella values win** — Parent `charts/sdd-navigator/values.yaml` overrides subchart defaults; fixing only `charts/api/values.yaml` was insufficient. Explicit Ansible `--set api.image.*` made the override durable.
4. **Security context UID `101`** — Align API `runAsUser`/`runAsGroup` with nginx-unprivileged expectations.
5. **Probe typing vs yamllint** — Prefer inline Helm integers for probe timings; suppress line-length with `# yamllint disable-line` rather than `>-` (which stringifies values and breaks kubeconform).
6. **CI yamllint invocation** — Standardize on `yamllint -d relaxed .` to avoid invalid inline YAML config with `|`.
7. **Demo strategy** — Keep `main` compliant; isolate the five requirement violations on `demo/violation` so CI enforces and demonstrates failure modes (especially orphan/missing `@req` via traceability).

---

## 5. What the Developer Controlled

The developer directed scope, acceptance criteria, and verification—not open-ended agent autonomy:

- Exact dependency block text and forbidden HTTPS Bitnami URL
- Dummy image/tag choices and probe removal instructions
- Precise Ansible `--set postgresql.image.tag=latest`
- The exact five violations (and later the exact revert checklist)
- Forbidden actions (e.g., do not modify `# @req` while fixing line length)
- Exact CI yamllint command string
- Required README contents and exact GitHub Actions URLs
- Required `PROCESS.md` section titles
- Local cluster operations context (minikube, env vars, playbook runs)
- Git branch intent (`main` vs `demo/violation`) and commit messaging outside the agent when publishing

The agent executed investigation, edits, and local verification under those constraints.

---

## 6. Course Corrections

| Issue | Correction |
|-------|------------|
| Helm template yamllint `found '-'` on `{{-` | Restructure template blocks (same-line includes / indentation) for parseability |
| HTTPS Bitnami repo unreachable | Move postgresql dependency to OCI registry |
| Missing app images | Dummy nginx images; adjust probes |
| Unavailable Bitnami image digest/tag | Ansible `--set postgresql.image.tag=latest` |
| `helm --wait` → `context deadline exceeded` | Diagnosed `ErrImagePull` on `sdd-coverage-api:1.0.0` from **umbrella** override; fixed parent values + Ansible `--set` |
| Violations applied on `main` | Full revert of the five changes on request |
| `>-` on `initialDelaySeconds` → string in kubeconform | Restore inline `{{ .Values... }}` integers + yamllint disable-line |
| Broken CI yamllint `-d "{extends: relaxed, ignore: \| ...}"` | Replace with `yamllint -d relaxed .` |
| Line-length chase vs schema validity | Prefer disable-line over YAML folding for typed K8s fields |

---

## 7. Self-Assessment

**What worked well**

- Requirements-driven structure (`requirements.yaml`, `@req`, CI jobs) made violations measurable.
- Live cluster feedback (`kubectl describe` / events) beat guessing on Helm timeouts.
- Separating compliant `main` from `demo/violation` produced clear CI evidence (pass vs fail).

**What was weak / costly**

- Early probe line-length fix used `>-`, which satisfied yamllint but broke Kubernetes integer typing—caught only after CI helm-validate.
- Image changes in the API subchart alone were insufficient; umbrella override knowledge should have been checked first.
- Intentional violations briefly polluted `main`, requiring an explicit revert cycle.

**Net outcome**

- Local Ansible deploy reached all pods Ready.
- `main` CI run succeeded after yamllint/probe fixes.
- `demo/violation` CI failed as intended (traceability on orphan/missing `@req`), demonstrating enforcement.

**Honest residual risks**

- Dummy nginx does not implement `/healthcheck` or `/stats`; validate role reports FAIL for those checks by design.
- `yamllint -d relaxed .` lints Helm templates as YAML and may surface template-syntax noise depending on tree state; templates remain Helm-first artifacts.
- PostgreSQL `latest` is pragmatic for demo availability, not a production pin.
