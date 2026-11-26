#!/usr/bin/env bash
# Add-ons aren't exposed outside the cluster by default. Kiali: http://localhost:20001
echo "Kiali: http://localhost:20001  (Graph -> namespace demo)"
exec kubectl port-forward svc/kiali -n istio-system 20001:20001
