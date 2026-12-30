#!/usr/bin/env bash

set -euo pipefail

CLUSTER_NAME="falco-lab"
CONFIG_FILE="infra/kind-config.yaml"

echo "Checking existing Kubernetes clusters..."

CLUSTERS=$(kind get clusters)


if grep -Fxq "$CLUSTER_NAME" <<< "$CLUSTERS"; then
    echo "Cluster '$CLUSTER_NAME' already exists."
else
    echo "Creating Kubernetes cluster..."

    kind create cluster \
        --name "$CLUSTER_NAME" \
        --config "$CONFIG_FILE" \
        --wait 180s

    echo "Cluster created successfully."
fi

echo "Waiting for all nodes to become ready..."

kubectl --context "kind-$CLUSTER_NAME" wait \
    --for=condition=Ready \
    nodes --all \
    --timeout=180s

kubectl --context "kind-$CLUSTER_NAME" get nodes
