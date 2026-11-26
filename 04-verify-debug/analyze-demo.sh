#!/usr/bin/env bash
# istioctl analyze inspects what is LIVE in the cluster and reports real problems. Needs Istio + the demo app (guide 02).
set -uo pipefail
cd "$(dirname "$0")/.."
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "a healthy namespace"
istioctl analyze -n demo

section "an unmeshed namespace: analyze notices it isn't labeled for injection"
kubectl create namespace unmeshed --dry-run=client -o yaml | kubectl apply -f -
kubectl create deployment hello -n unmeshed --image=nginx:1.25 >/dev/null 2>&1 || true
istioctl analyze -n unmeshed

section "apply a semantically broken VirtualService, then analyze again"
kubectl apply -f 04-verify-debug/broken/virtualservice-bad-host.yaml
istioctl analyze -n demo

section "the same, across every namespace (-A)"
istioctl analyze -A 2>&1 | head -20

section "fix it: delete the bad resource and re-analyze"
kubectl delete -f 04-verify-debug/broken/virtualservice-bad-host.yaml
istioctl analyze -n demo
echo
echo "Habit: run analyze after ANY configuration change, not only when something looks broken."
