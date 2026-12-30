# CloudComputing
## Runtime Threat Detection in Kubernetes with Falco

Cloud Computing Project – JKU Linz
Winter Semester 2026/2027

This project implements runtime security monitoring in
Kubernetes using Falco, modern eBPF and Falcosidekick.

## M1 – Kubernetes Lab Environment

Follow the [Kubernetes Lab Setup](infra/README.md)
to prepare the local infrastructure.

```bash
make tools
make cluster
make check
```

## M2 – Falco Deployment and Configuration

Responsible: Masoud Masaeli

Deploy Falco and Falcosidekick using Helm.

```bash
make falco
```

Verify the deployment.

```bash
make falco-check
```

Access the security dashboard.

```bash
make falco-ui
```

Dashboard: http://localhost:2802

### Configuration and Documentation

- [Falco Helm Configuration](helm/falco-values.yaml)
- [Falco Deployment Guide](docs/falco.md)
- [Project Proposal](PROPOSAL.md)

### Available Commands

| Command | Description |
|---------|-------------|
| make tools | Install required tools |
| make cluster | Create Kubernetes cluster |
| make check | Verify cluster health |
| make falco | Deploy Falco and Falcosidekick |
| make falco-check | Verify Falco deployment |
| make falco-ui | Access security dashboard |
| make falco-remove | Uninstall Falco |
| make clean | Delete Kubernetes cluster |
