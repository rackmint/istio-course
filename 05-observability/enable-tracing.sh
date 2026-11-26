#!/usr/bin/env bash
# Wire traces to the sample Jaeger backend (an addition to the guide: it covers installing the add-ons, not the tracing wiring).
# For an istioctl install. For a Helm install, apply tracing-helm-values.yaml with helm upgrade, then the Telemetry resource.
set -euo pipefail
cd "$(dirname "$0")"
istioctl install -f tracing-meshconfig.yaml -y
kubectl apply -f telemetry-tracing.yaml
echo "Restart workloads so sidecars pick it up: kubectl rollout restart deploy -n demo"
echo "Then: ./traffic.sh on && ./open-tracing.sh"
