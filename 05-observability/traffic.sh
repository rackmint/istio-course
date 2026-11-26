#!/usr/bin/env bash
# Kiali's graph reflects OBSERVED traffic over a time window: no requests, nothing to draw. Toggle the load generators.
#   ./05-observability/traffic.sh on|off
set -euo pipefail
case "${1:-}" in
  on)  R=1 ;;
  off) R=0 ;;
  *)   echo "Usage: $0 on|off" >&2; exit 1 ;;
esac
kubectl scale deploy/loadgen -n demo --replicas=$R
kubectl scale deploy/orphan-caller -n demo --replicas=$R 2>/dev/null || true
echo "load generators: $R replica(s). Refresh Kiali after a few seconds."
