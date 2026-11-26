#!/usr/bin/env bash
# The sample tracing backend (Jaeger): http://localhost:16686
echo "Jaeger: http://localhost:16686"
exec kubectl port-forward svc/tracing -n istio-system 16686:80
