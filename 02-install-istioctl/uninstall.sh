#!/usr/bin/env bash
# --purge removes everything the install added, including resources from other profiles you may have tried.
set -euo pipefail
istioctl uninstall --purge -y
kubectl delete namespace istio-system --ignore-not-found
