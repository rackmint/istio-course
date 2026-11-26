#!/usr/bin/env bash
# Grafana with Istio's pre-built dashboards: http://localhost:3000
echo "Grafana: http://localhost:3000  (Dashboards -> Istio)"
exec kubectl port-forward svc/grafana -n istio-system 3000:3000
