#!/usr/bin/env bash
# Install Istio with Helm: three charts, in order. Pin the version you have tested:
#   ISTIO_VERSION=<version> ./03-install-helm/install.sh
# (Chart versions match Istio releases. List them: helm search repo istio/istiod --versions)
set -euo pipefail
cd "$(dirname "$0")"
helm repo add istio https://istio-release.storage.googleapis.com/charts >/dev/null 2>&1 || true
helm repo update >/dev/null

if [[ -z "${ISTIO_VERSION:-}" ]]; then
  echo "Set ISTIO_VERSION. Recent chart versions:"; helm search repo istio/istiod --versions | head -6; exit 1
fi

# 1. CRDs and cluster-wide resources: must land first
helm upgrade --install istio-base istio/base -n istio-system --create-namespace --version "$ISTIO_VERSION"
# 2. The control plane
helm upgrade --install istiod istio/istiod -n istio-system --version "$ISTIO_VERSION" -f helm/istiod-values.yaml --wait
# 3. The ingress gateway (optional: a mesh with only sidecar-to-sidecar traffic can skip it)
helm upgrade --install istio-ingressgateway istio/gateway -n istio-system --version "$ISTIO_VERSION" -f helm/gateway-values.yaml

echo; kubectl get pods -n istio-system
helm list -n istio-system
