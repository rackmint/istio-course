#!/usr/bin/env bash
# "There's no separate apply-the-operator-config step: the helm upgrade IS the apply step."
# Changes a value, upgrades, and shows the effect. Run after install.sh and after meshing the demo app
# (kubectl create ns demo && kubectl label ns demo istio-injection=enabled && kubectl apply -n demo -f apps/chain.yaml).
set -euo pipefail
cd "$(dirname "$0")"
: "${ISTIO_VERSION:?Set ISTIO_VERSION to the version you installed}"

echo "== mesh-wide access log setting, as the cluster has it now"
kubectl get configmap istio -n istio-system -o yaml | grep -i accessLogFile || echo "(accessLogFile not set)"

echo; echo "== change the value: turn access logging OFF, helm upgrade"
helm upgrade istiod istio/istiod -n istio-system --version "$ISTIO_VERSION" -f helm/istiod-values.yaml --set meshConfig.accessLogFile="" --wait
kubectl get configmap istio -n istio-system -o yaml | grep -i accessLogFile || echo "(accessLogFile no longer set)"

echo; echo "== and back ON (the values file is the source of truth)"
helm upgrade istiod istio/istiod -n istio-system --version "$ISTIO_VERSION" -f helm/istiod-values.yaml --wait
kubectl get configmap istio -n istio-system -o yaml | grep -i accessLogFile

echo; echo "== see it work: recent sidecar access logs from the web Pod (needs the demo app; restart Pods to pick up the new setting)"
kubectl logs -n demo deploy/web-v1 -c istio-proxy --tail 3 2>/dev/null || echo "(demo app not deployed)"
