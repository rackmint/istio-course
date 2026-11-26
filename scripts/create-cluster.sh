#!/usr/bin/env bash
# A disposable local cluster (needs Docker and kind). Istio's control plane and gateways need real CPU and memory:
# give Docker at least 4 CPUs and 8 GB. (On minikube instead: minikube start --cpus=4 --memory=8192)
# Use a separate cluster for the istioctl and Helm install guides:  ./scripts/create-cluster.sh istio-helm
set -euo pipefail
NAME="${1:-istio-istioctl}"
kind create cluster --name "$NAME"
kubectl cluster-info --context "kind-$NAME"
