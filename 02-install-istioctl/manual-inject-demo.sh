#!/usr/bin/env bash
# Mesh ONE workload without labeling its namespace: istioctl kube-inject merges the sidecar into the manifest.
# Useful for a namespace with mixed meshed and unmeshed workloads.
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl create namespace mixed --dry-run=client -o yaml | kubectl apply -f -

echo "== manual injection: the namespace is NOT labeled"
kubectl get namespace mixed --show-labels
istioctl kube-inject -f apps/standalone.yaml | kubectl apply -n mixed -f -
kubectl rollout status deploy/standalone -n mixed --timeout=180s
kubectl get pods -n mixed        # READY 2/2 even though the namespace has no injection label
echo
echo "This is the manual equivalent of what the namespace label triggers automatically."
