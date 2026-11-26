#!/usr/bin/env bash
# List Deployments and Services without an `app` label in the given namespaces (default: demo).
# Usage: ./find-missing-app-label.sh [namespace ...]
set -uo pipefail
NAMESPACES=("$@"); [[ ${#NAMESPACES[@]} -eq 0 ]] && NAMESPACES=(demo)
found=0
for ns in "${NAMESPACES[@]}"; do
  out="$(kubectl get deployments,services -n "$ns" -l '!app' --no-headers 2>/dev/null | grep -v '^service/kubernetes ' || true)"
  if [[ -n "$out" ]]; then echo "namespace $ns:"; echo "$out" | sed 's/^/  missing app label: /'; found=1; fi
done
[[ $found -eq 0 ]] && echo "All Deployments and Services have an app label."
exit 0
