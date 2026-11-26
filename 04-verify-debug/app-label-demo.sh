#!/usr/bin/env bash
# The silent gotcha: a workload without an `app` label works fine in the mesh but confuses Kiali and label-keyed features.
# Deploys one such workload next to the healthy app so you can compare them in Kiali (guide 05).
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -n demo -f apps/no-app-label.yaml
kubectl rollout status deploy/orphan deploy/orphan-caller -n demo --timeout=180s >/dev/null

echo "== everything works: Pods deployed, sidecars injected (2/2)"
kubectl get pods -n demo
echo; echo "== but look at the labels: 'orphan' has no APP"
kubectl get pods -n demo -L app
echo; echo "== find workloads and services missing the label"
./04-verify-debug/find-missing-app-label.sh demo
echo
echo "Next: ./05-observability/install-addons.sh, then open Kiali's graph: 'orphan' won't be identified correctly."
echo "Fix it with ./04-verify-debug/fix-app-label.sh"
