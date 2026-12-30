# Falco Deployment and Configuration

## 1. Overview

This milestone introduces runtime threat detection into the
Kubernetes environment established in M1.

Falco monitors Linux system calls using modern eBPF and
evaluates runtime events against predefined security rules.

Falcosidekick forwards generated alerts to the web dashboard
for centralized monitoring and visualization.

## 2. Architecture

```mermaid
flowchart TD
    A[Kubernetes Workloads] --> B[Linux Kernel]
    B --> C[Modern eBPF]
    C --> D[Falco DaemonSet]
    D --> E[Security Rules]
    E --> F[JSON Alerts]
    F --> G[Falcosidekick]
    G --> H[Falcosidekick Web UI]
```

## 3. Technology Stack

| Component | Purpose |
|-----------|---------|
| Kubernetes | Container orchestration |
| kind | Local Kubernetes cluster |
| Helm | Application deployment |
| Falco | Runtime threat detection |
| Modern eBPF | Kernel event collection |
| Falcosidekick | Alert forwarding |
| Falcosidekick UI | Alert visualization |

## 4. Prerequisites

- Ubuntu Linux or WSL2 with a compatible Linux kernel
- Docker
- Kubernetes cluster created during M1
- Helm 3
- kubectl
- GNU Make

Verify the Kubernetes environment.

```bash
export PATH="$HOME/.local/share/falco-lab/bin:$PATH"

make check
```

The cluster should contain one control-plane node and
one worker node, both in Ready state.

## 5. Falco Deployment

Run the following command from the repository root.

```bash
make falco
```

The deployment performs the following operations.

- Configure the official Falco Helm repository.
- Create the falco namespace if necessary.
- Deploy Falco as a DaemonSet.
- Enable the modern eBPF driver.
- Enable the default security rules.
- Enable structured JSON output.
- Deploy Falcosidekick and its web interface.

The configuration is maintained in
[falco-values.yaml](../helm/falco-values.yaml).

## 6. Deployment Verification

```bash
make falco-check
```

Additional verification commands:

```bash
kubectl --context kind-falco-lab get pods -n falco -o wide

kubectl --context kind-falco-lab get daemonsets -n falco

kubectl --context kind-falco-lab get services -n falco
```

Expected results:

- Two ready Falco pods, one per node.
- Running Falcosidekick workloads.
- Available Falcosidekick UI service.
- No persistent CrashLoopBackOff errors.

Since kind nodes share the underlying Linux kernel,
duplicate alerts may occur and should be considered
during the evaluation.

## 7. Dashboard Access

Start local port forwarding.

```bash
make falco-ui
```

Open the dashboard in a browser.

http://localhost:2802

Keep the port-forwarding terminal open during the demo.

## 8. Runtime Detection Test

The first validation uses scenario S2 from the project
proposal, an interactive shell inside a container.

Create a temporary test pod.

```bash
kubectl --context kind-falco-lab run falco-test \
  --image=busybox:1.36.1 \
  --restart=Never \
  -- sleep 600
```

Wait until the pod is ready.

```bash
kubectl --context kind-falco-lab wait \
  --for=condition=Ready pod/falco-test \
  --timeout=120s
```

Start an interactive shell.

```bash
kubectl --context kind-falco-lab exec -it falco-test -- /bin/sh
```

Exit the shell.

```bash
exit
```

Expected detection:

**Terminal shell in container**

Check the Falcosidekick dashboard and Falco logs.

```bash
kubectl --context kind-falco-lab logs \
  -n falco \
  -l app.kubernetes.io/name=falco \
  -c falco \
  --since=5m --tail=-1
```

Remove the temporary test pod.

```bash
kubectl --context kind-falco-lab delete pod falco-test
```

## 9. Success Criteria

| Requirement | Expected Result | Status |
|-------------|-----------------|--------|
| Falco deployment | Running on both nodes | Pending |
| Modern eBPF | Successfully initialized | Pending |
| Default rules | Successfully loaded | Pending |
| JSON logging | Enabled and verified | Pending |
| Falcosidekick UI | Accessible | Pending |
| Interactive shell detection | Alert generated | Pending |
| Alert latency | ≤ 5 seconds | Pending |

## 10. Evidence

Store the screenshot of the first verified security alert
in the following location.

`docs/screenshots/m2-first-alert.png`

Record the rule name, timestamp, namespace, pod name and
measured detection latency.

## 11. Troubleshooting

If Falco fails to start, inspect the pod logs and events.

```bash
kubectl --context kind-falco-lab describe daemonset falco -n falco

kubectl --context kind-falco-lab logs \
  -n falco daemonset/falco -c falco

kubectl --context kind-falco-lab get events \
  -n falco --sort-by=.metadata.creationTimestamp
```

Verify kernel compatibility, eBPF support, node scheduling
and container runtime availability.

## 12. Cleanup

Remove Falco while keeping the Kubernetes cluster.

```bash
make falco-remove
```

## 13. References

- [Falco Documentation](https://falco.org/docs/)
- [Official Helm Charts](https://github.com/falcosecurity/charts)
- [Falcosidekick](https://github.com/falcosecurity/falcosidekick)
- [Kubernetes](https://kubernetes.io/docs/)
- [kind](https://kind.sigs.k8s.io/)
