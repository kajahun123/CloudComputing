# Project Proposal: Runtime Threat Detection in Kubernetes with Falco

**Course:** Cloud Computing (JKU Linz, Winter Term 2026/27)  
**Topic:** Security (Cloud-Native Runtime Security)  
**Repository:** [github.com/kajahun123/CloudComputing](https://github.com/kajahun123/CloudComputing)  
**Proposal date:** 2.12.2026

## Team members

| Name | Student ID |
| --- | --- |
| Masoud Masaeli | k12630968 |
| Márton Krajcsi | k12551407 |
| Adham Elghamry | k12444808 |
| Rareș Cazan | k12633217 |

## 1. Abstract

Containers and Kubernetes have made it easy to deploy workloads at scale, but they have also made runtime attacks harder to see. Static measures such as image scanning and admission policies cannot detect what a container does after it has started. This project deploys Falco, the CNCF graduated runtime security tool, on a Kubernetes cluster. Falco watches system calls at kernel level (via eBPF) and enriches them with container and Kubernetes metadata to detect suspicious behaviour in near real time.

We will build a reproducible lab environment, write custom detection rules and forward alerts to a visual dashboard. In a live demo we will simulate attacker behaviour inside a cluster, for example a pod kept alive with `sleep infinity`, an interactive shell inside a running container, or reads of sensitive files, and show that Falco detects each of these actions within seconds.

## 2. Motivation and Background

- **Problem:** Once an attacker gets into a container (through a vulnerable application, a leaked credential or a malicious image), their activity often looks like normal workload traffic. Without runtime visibility, the compromise goes unnoticed.
- **Why Falco:** Falco is the de-facto open-source standard for runtime threat detection in cloud-native environments. It is a CNCF graduated project, it runs as a DaemonSet on every node, and it describes detections in a readable YAML rule language.
- **How it works:**
  1. A kernel driver (by default the modern eBPF probe) captures system calls on each node.
  2. The Falco engine enriches each event with container and Kubernetes metadata (pod, namespace, image).
  3. Events are evaluated against rules (`condition`). When a rule matches, Falco emits an alert (`output`) with a priority level.
  4. Falcosidekick forwards alerts to outputs such as a web UI, Slack or a webhook.

## 3. Objectives

| # | Objective | Measurable outcome |
| --- | --- | --- |
| O1 | Provide a reproducible Kubernetes lab environment | The cluster can be created from scratch with a single script/Makefile target |
| O2 | Deploy Falco and Falcosidekick on Kubernetes using Helm | Falco pods are `Running` on all nodes, events are visible in Falcosidekick UI |
| O3 | Write custom Falco rules for the demo scenarios | At least 3 custom rules, versioned in the repository and loaded via Helm values |
| O4 | Simulate suspicious activity and demonstrate detection | Every attack scenario produces the expected alert (≤ 5 s latency) |
| O5 | Document the setup, rules and results | `README.md` with architecture, setup guide, demo walkthrough and lessons learned |

## 4. Scope

### 4.1 In Scope

- Local Kubernetes cluster using `kind` (Kubernetes in Docker), with `minikube` as a fallback.
- Installation of Falco (modern eBPF driver) and Falcosidekick + Falcosidekick UI via the official Helm charts.
- Use of the Falco default (stable) ruleset, plus custom rules written by the team.
- Attack simulation with intentionally “suspicious” pods and scripted commands (see Section 6).
- Alert visualisation in Falcosidekick UI and as structured JSON logs.
- Automation scripts (`Makefile` / shell scripts) for setup, the demo and teardown.
- Documentation and a live demonstration.

### 4.2 Out of Scope

- Production hardening or a multi-cluster deployment.
- Automated response and remediation (e.g., killing pods automatically via Falco Talon). This may be shown as an optional stretch goal only.
- Detection of real malware or exploitation of real CVEs. All attacks are harmless simulations.
- Managed cloud clusters (EKS, AKS, GKE), because of cost. The setup is designed to be portable to them.
- Comparison with commercial runtime security products.

### 4.3 Stretch Goals (only if time allows)

- Kubernetes audit log detection with the Falco `k8saudit` plugin (e.g., detecting `kubectl exec` or the creation of privileged pods at API level).
- Alert forwarding to an external channel (Slack/Discord webhook).
- Prometheus/Grafana metrics for Falco.

## 5. Architecture

```mermaid
flowchart LR
    attacker["Attacker simulation scripts / kubectl exec"]

    subgraph cluster["Kubernetes cluster (kind)"]
        subgraph worker["Worker node(s)"]
            app["Demo pod: suspicious-app"]
            sleeper["Demo pod: sleeper"]
            kernel["Linux kernel syscalls"]
            falco["Falco DaemonSet"]
            app -->|syscalls| kernel
            sleeper -->|syscalls| kernel
            kernel -->|modern eBPF| falco
        end

        rules[("Custom rules<br/>ConfigMap / Helm values")]
        rules --> falco
        falco -->|alerts JSON| sidekick["Falcosidekick"]
        sidekick --> ui["Falcosidekick UI"]
    end

    attacker --> app
    attacker --> sleeper
    ui --> audience["User / Demo audience"]
```

### Technology stack

| Component | Purpose |
| --- | --- |
| Docker + kind | Local multi-node Kubernetes cluster |
| kubectl, Helm 3 | Cluster management and package deployment |
| Falco (modern eBPF driver) | Runtime syscall monitoring and rule engine |
| Falcosidekick + UI | Alert forwarding and visualisation |
| Bash / Makefile | Automation of setup, demo and teardown |
| GitHub | Version control, documentation, issue tracking for milestones |

### M2 – Falco Deployment and Configuration

Falco is deployed as a Kubernetes DaemonSet using the
official Helm chart and the modern eBPF driver.

The deployment includes structured JSON logging,
Falcosidekick integration and a web-based dashboard
for centralized security monitoring.

Deployment configuration and validation procedures
are maintained in the following files.

- [Helm Configuration](helm/falco-values.yaml)
- [Deployment and Validation Guide](docs/falco.md)

The initial validation uses scenario S2 to verify
default rule functionality before introducing
custom detection rules in M3.
## 6. Demo Scenarios (Attack Simulations)

Each scenario is triggered by a script in `demo/` and must produce a visible Falco alert.

| # | Scenario | Simulated action | Expected detection |
| --- | --- | --- | --- |
| S1 | **Idle persistence pod** (main demo) | Pod or process runs `sleep infinity` to stay alive, which is typical for a rogue or backdoor container | Custom rule `Suspicious Sleep Infinity in Container` |
| S2 | **Interactive shell in container** | `kubectl exec -it <pod> -- /bin/sh` | Default rule `Terminal shell in container` |
| S3 | **Sensitive file access** | `cat /etc/shadow` inside a container | Default rule for reading sensitive files (or custom rule) |
| S4 | **Package installation at runtime** (container drift) | `apt-get install` / `apk add` inside a running container | Custom rule `Package Management in Running Container` |
| S5 | **Suspicious network tool** | Running `nc` / `ncat` (reverse-shell pattern) | Custom rule `Netcat Executed in Container` |

### Example custom rule (S1)

```yaml
- rule: Suspicious Sleep Infinity in Container
  desc: >
    Detects a process running "sleep infinity" inside a container. Attackers
    often use this technique to keep a compromised or rogue pod alive.
  condition: >
    spawned_process and container
    and proc.name = "sleep" and proc.args contains "infinity"
  output: >
    Suspicious "sleep infinity" started in container
    (user=%user.name cmd=%proc.cmdline container=%container.name
    image=%container.image.repository ns=%k8s.ns.name pod=%k8s.pod.name)
  priority: WARNING
  tags: [container, persistence, custom]
```

### Success criteria for the demo

- Every scenario S1-S5 raises the expected alert in Falcosidekick UI.
- Alert latency from the action to the visible alert is ≤ 5 seconds.
- Benign baseline activity (normal pod start, health checks) produces no alerts from the custom rules (no false positives).

## 7. Milestones and Timeline

| Milestone | Description | Deliverables | Due date |
| --- | --- | --- | --- |
| M0 - Proposal | Define scope, architecture, plan and responsibilities | `PROPOSAL.md` on GitHub | 2.12.2026 |
| M1 - Lab environment | kind cluster, Helm setup, automation scripts | `infra/` scripts, cluster reproducible via `make cluster` | [DD.MM.2026] |
| M2 - Falco deployment | Falco + Falcosidekick + UI running, default rules active, first alert verified | `helm/falco-values.yaml`, screenshot of first alert | [DD.MM.2027] |
| M3 - Custom rules & attack simulations | Custom rules for S1-S5, demo scripts, false-positive testing | `rules/custom-rules.yaml`, `demo/*.sh`, test results | [DD.MM.2027] |
| M4 - Documentation & demo preparation | README, architecture diagram, demo walkthrough, rehearsal | `README.md`, slides, recorded backup demo | [DD.MM.2027] |
| M5 - Final presentation | Live demo and presentation | Final presentation | [DD.MM.2027] |

Progress is tracked with GitHub Issues and a GitHub Project board. Each milestone corresponds to a GitHub Milestone.

## 8. Responsibilities (Who Does What?)

| Area / Task | Responsible | Support |
| --- | --- | --- |
| Project coordination, GitHub repo & milestone tracking | Masoud Masaeli | all |
| Kubernetes lab environment (kind, Helm, automation scripts, Makefile) - M1 | Márton Krajcsi | Masoud Masaeli |
| Falco & Falcosidekick deployment and configuration - M2 | Masoud Masaeli | Márton Krajcsi |
| Custom rule development (S1, S4, S5) - M3 | Rareș Cazan | Adham Elghamry |
| Attack simulation scripts and demo manifests (S1-S5) - M3 | Adham Elghamry | Rareș Cazan |
| False-positive testing and validation of alerts - M3 | Adham Elghamry | Masoud Masaeli |
| Documentation (`README.md`, architecture diagram, screenshots) - M4 | Rareș Cazan | all |
| Presentation slides, live-demo rehearsal and backup recording - M4/M5 | Rareș Cazan | Márton Krajcsi |

All members review each other's pull requests. No change is merged into `main` without at least one review.

## 9. Planned Repository Structure

```text
.
├── PROPOSAL.md
├── README.md
├── Makefile                 # make cluster | make falco | make demo | make clean
├── infra/
│   └── kind-config.yaml     # multi-node kind cluster definition
├── helm/
│   └── falco-values.yaml    # Falco + Falcosidekick configuration
├── rules/
│   └── custom-rules.yaml    # team-written Falco rules
├── demo/
│   ├── manifests/           # suspicious demo pods
│   ├── s1-sleep-infinity.sh
│   ├── s2-shell.sh
│   └── ...
└── docs/
    ├── architecture.md
    └── screenshots/
```

## 10. Risks and Mitigation

| Risk | Impact | Mitigation |
| --- | --- | --- |
| eBPF driver not supported on a team member's host (e.g., Docker Desktop on macOS/Windows) | Falco cannot capture events | Use a Linux VM or WSL2 with a recent kernel; minikube with a VM driver as fallback |
| Too many false positives from default rules make the demo noisy | Alerts hard to follow | Filter the UI by priority/tag, add tuned exceptions, use custom tags for demo rules |
| Live demo fails during the presentation | Loss of points | Rehearse beforehand and keep a recorded backup demo video |
| Time conflicts with other courses | Delayed milestones | Weekly sync meeting, early buffer before M5, task re-assignment through the GitHub board |

## 11. References

- Falco documentation - https://falco.org/docs/
- Falco rules reference - https://falco.org/docs/reference/rules/
- Falco Helm charts - https://github.com/falcosecurity/charts
- Falcosidekick - https://github.com/falcosecurity/falcosidekick
- kind (Kubernetes in Docker) - https://kind.sigs.k8s.io/
- MITRE ATT&CK for Containers - https://attack.mitre.org/matrices/enterprise/containers/

