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

If `docker ps` shows an error, fix the Docker connection before continuing.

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

Both nodes should show `Ready`. An empty Helm release list is normal.

## 5. Remove the lab (optional)

This deletes the local cluster and its workloads.

```bash
make clean
```
