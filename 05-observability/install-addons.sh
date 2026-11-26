#!/usr/bin/env bash
# Apply the sample observability add-ons that ship in Istio's release bundle (samples/addons): Prometheus, Grafana, Kiali, Jaeger.
# These are for evaluation and learning, not a production deployment of each tool.
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/env.sh >/dev/null 2>&1 || true
[[ -d "${ISTIO_DIR:-}/samples/addons" ]] || { echo "samples/addons not found: ./scripts/install-istioctl.sh first" >&2; exit 1; }

kubectl apply -f "$ISTIO_DIR/samples/addons"
echo "Waiting for the add-ons..."
for d in prometheus grafana kiali; do kubectl rollout status deploy/$d -n istio-system --timeout=300s; done
kubectl get pods -n istio-system
