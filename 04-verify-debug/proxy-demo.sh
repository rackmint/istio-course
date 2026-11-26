#!/usr/bin/env bash
# Is every sidecar in sync, and what is ONE sidecar actually running? Needs Istio + the demo app.
set -uo pipefail
echo "== proxy-status: every sidecar istiod knows, and whether it has the latest config (SYNCED) or is behind (STALE / error)"
istioctl proxy-status
echo "A sidecar stuck STALE often explains a routing change that 'isn't taking effect' on one Pod. Check this before blaming the config."

POD="$(kubectl get pod -n demo -l app=web -o jsonpath='{.items[0].metadata.name}')"
for kind in routes clusters listeners; do
  echo; echo "== istioctl proxy-config $kind $POD -n demo   (first lines)"
  istioctl proxy-config "$kind" "$POD" -n demo | head -12
done
