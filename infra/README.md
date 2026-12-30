# Local Kubernetes Lab

Use Ubuntu or Ubuntu on WSL 2. Start Docker first. On Windows, enable Ubuntu
under **Docker Desktop → Settings → Resources → WSL Integration**.

## 1. Install the prerequisites

Open an Ubuntu terminal and run:

```bash
sudo apt update
sudo apt install -y make curl ca-certificates tar coreutils
docker ps
```

## 2. Install the tools

Open the project folder containing the `Makefile`. Run this once to install
kind, kubectl and Helm 3:

```bash
make tools
```

## 3. Start the lab

```bash
make cluster
make helm-repo
```

This creates the Kubernetes cluster and adds the Falco chart repository.
It does not install Falco.

## 4. Check the lab

```bash
make check
```

Both nodes should show `Ready`.

## 5. Deploy Falco (M2)

After verifying that both Kubernetes nodes are ready,
deploy Falco and Falcosidekick.

```bash
make falco
make falco-check
make falco-ui
```

Follow the [Falco Deployment Guide](../docs/falco.md)
for configuration details and runtime detection testing.

## 6. Remove the lab (optional)
This deletes the local cluster and its workloads.

```bash
make clean
```
