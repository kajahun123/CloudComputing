#!/usr/bin/env bash

set -euo pipefail

KIND_VERSION="v0.33.0"
KUBECTL_VERSION="v1.37.0"
HELM_VERSION="v3.22.2"

INSTALL_DIR="$HOME/.local/share/falco-lab/bin"

#Determine CPU architecture
case "$(uname -m)" in
    x86_64) ARCH="amd64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *)
        echo "Unsopported CPU architecture"
        exit 1
        ;;
esac

mkdir -p "$INSTALL_DIR"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf -- "$TEMP_DIR"' EXIT

cd "$TEMP_DIR"

download() {
    curl --fail --location --show-error --silent \
        --connect-timeout 15 \
        --retry 3 \
        --retry-delay 2 \
        "$1" --output "$2"
}

verify() {
    local checksum
    checksum=$(awk 'NR ==1 {print $1}' "$1.sha256")
    printf '%s %s\n' "$checksum" "$1" | sha256sum --check -
}

#Install kind
echo "Installing kind..."

URL="https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${ARCH}"

download "$URL" kind
download "$URL.sha256sum" kind.sha256
verify kind

install -m 0755 kind "$INSTALL_DIR/kind"

#Install kubectl
echo "Installing kubectl..."

URL="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl"

download "$URL" kubectl
download "$URL.sha256" kubectl.sha256
verify kubectl

install -m 0755 kubectl "$INSTALL_DIR/kubectl"

#Install Helm
echo "Installing Helm..."

URL="https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz"

download "$URL" helm.tar.gz
download "$URL.sha256sum" helm.tar.gz.sha256
verify helm.tar.gz

tar -xzf helm.tar.gz

install -m 0755 "linux-${ARCH}/helm" "$INSTALL_DIR/helm"

echo "All tools installed successfully."

