#!/usr/bin/env bash
# istioctl validate checks a FILE before you apply it (schema errors, invalid field values). Reflex: validate, then apply.
set -uo pipefail
cd "$(dirname "$0")/.."
echo "== a valid file";   istioctl validate -f 04-verify-debug/good-virtualservice.yaml && echo "-> safe to kubectl apply"
echo; echo "== an invalid file (bad timeout, negative retry attempts)"
istioctl validate -f 04-verify-debug/broken/virtualservice-invalid.yaml || echo "-> rejected before it ever reached the cluster"
echo; echo "== the semantic problem validate CAN'T see (host doesn't exist): validate passes, analyze catches it"
istioctl validate -f 04-verify-debug/broken/virtualservice-bad-host.yaml && echo "-> validate says OK; run ./04-verify-debug/analyze-demo.sh to see analyze flag it"
