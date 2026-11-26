#!/usr/bin/env bash
# Each release separately, roughly the reverse of install order: later charts can depend on resources the base chart created.
set -uo pipefail
helm uninstall istio-ingressgateway -n istio-system
helm uninstall istiod -n istio-system
helm uninstall istio-base -n istio-system
kubectl delete namespace istio-system --ignore-not-found
