#!/usr/bin/env bash
# Remove the demo namespaces. Pass --cluster NAME to delete a kind cluster too (default names: istio-istioctl, istio-helm).
set -uo pipefail
kubectl delete namespace demo mixed unmeshed --ignore-not-found
if [[ "${1:-}" == "--cluster" ]]; then
  kind delete cluster --name "${2:-istio-istioctl}"
fi
echo "Done. To remove Istio itself: istioctl uninstall --purge -y (istioctl install) or the helm uninstall commands in 03-install-helm."
