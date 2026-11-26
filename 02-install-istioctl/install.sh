#!/usr/bin/env bash
# Install Istio with the demo profile and confirm it is healthy. Needs a cluster and istioctl on PATH (source scripts/env.sh).
set -euo pipefail
command -v istioctl >/dev/null || { echo "istioctl not on PATH: ./scripts/install-istioctl.sh && source scripts/env.sh" >&2; exit 1; }

echo "== available profiles"; istioctl profile list
echo; echo "== installing the demo profile (control plane + ingress and egress gateways, light enough for a local cluster)"
istioctl install --set profile=demo -y
echo; kubectl get pods -n istio-system
echo
echo "Installing Istio changed NOTHING about existing workloads: no sidecars appear until you enable injection."
