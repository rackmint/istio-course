#!/usr/bin/env bash
# A tour of the architecture on a live mesh: control plane, data plane, injection, certificates.
# Run after guide 02 (Istio installed, apps/chain.yaml deployed in a labeled "demo" namespace).
set -uo pipefail
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "CONTROL PLANE: istiod runs in istio-system"
kubectl get pods -n istio-system -l app=istiod

section "DATA PLANE: every meshed Pod has a sidecar (READY 2/2), unmeshed would show 1/1"
kubectl get pods -n demo

section "INJECTION is a webhook: Pods created in a labeled namespace are modified at creation time"
kubectl get mutatingwebhookconfiguration | grep -i istio
kubectl get namespace demo --show-labels

section "CONFIGURATION DISTRIBUTION: istiod pushes config to every sidecar (SYNCED = up to date)"
istioctl proxy-status

section "CERTIFICATE AUTHORITY: the certificates istiod issued to one sidecar, used for mutual TLS"
POD="$(kubectl get pod -n demo -l app=web -o jsonpath='{.items[0].metadata.name}')"
istioctl proxy-config secret "$POD" -n demo

section "TRANSPARENCY: the app container is untouched; the proxy sits in the path"
kubectl get pod "$POD" -n demo -o jsonpath='{range .spec.containers[*]}container: {.name}{"\n"}{end}{range .spec.initContainers[*]}init container: {.name}{"\n"}{end}'
echo "(depending on your Istio version, istio-proxy may be listed under init containers: a native sidecar)"
