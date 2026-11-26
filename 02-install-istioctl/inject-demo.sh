#!/usr/bin/env bash
# Namespace-wide automatic injection, step by step: deploy FIRST (1/1, no sidecar), THEN label and recreate (2/2).
set -euo pipefail
cd "$(dirname "$0")/.."
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "deploy into an UNlabeled namespace: no sidecars"
kubectl create namespace demo --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n demo -f apps/chain.yaml >/dev/null
kubectl rollout status deploy/web-v1 deploy/api-v1 deploy/db-v1 -n demo --timeout=180s >/dev/null
kubectl get pods -n demo          # READY 1/1

section "label the namespace: only Pods created AFTER this are injected"
kubectl label namespace demo istio-injection=enabled --overwrite
kubectl get namespace demo --show-labels
kubectl get pods -n demo          # still 1/1: existing Pods aren't modified

section "recreate the Pods so they pick up the sidecar"
kubectl rollout restart deployment -n demo
kubectl rollout status deploy/web-v1 deploy/api-v1 deploy/db-v1 -n demo --timeout=180s >/dev/null
kubectl get pods -n demo          # READY 2/2

section "what is that second container?"
POD="$(kubectl get pod -n demo -l app=web -o jsonpath='{.items[0].metadata.name}')"
kubectl get pod "$POD" -n demo -o jsonpath='containers:      {range .spec.containers[*]}{.name} {end}{"\n"}init containers: {range .spec.initContainers[*]}{.name} {end}{"\n"}'
echo "istio-init configures traffic interception; istio-proxy is the Envoy sidecar."
echo "(Depending on your Istio version, istio-proxy is listed as a native sidecar under init containers.)"
echo "Full detail: kubectl describe pod $POD -n demo"
