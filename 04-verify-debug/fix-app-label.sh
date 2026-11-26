#!/usr/bin/env bash
# Add the app label. A Deployment's selector is immutable, so the fix recreates it with app in the selector too.
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl delete -f apps/no-app-label.yaml --ignore-not-found
kubectl apply -n demo -f apps/no-app-label-fixed.yaml
kubectl rollout status deploy/orphan -n demo --timeout=180s
kubectl get pods -n demo -L app
./04-verify-debug/find-missing-app-label.sh demo
