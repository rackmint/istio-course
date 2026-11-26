#!/usr/bin/env bash
# Maintainer check: YAML and shell syntax; if istioctl is on PATH, `istioctl validate` on the Istio resources.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    sys.exit("PyYAML not installed (pip install pyyaml)")
n = 0
for f in glob.glob("**/*.yaml", recursive=True):
    if "/.istio/" in f: continue
    list(yaml.safe_load_all(open(f))); n += 1
print(f"{n} YAML files OK")
PY
for f in scripts/*.sh 0*/*.sh; do [[ -f "$f" ]] && bash -n "$f"; done
echo "shell syntax OK"
if command -v istioctl >/dev/null; then
  istioctl validate -f 04-verify-debug/broken/virtualservice-bad-host.yaml && echo "validate: bad-host.yaml is schema-valid (the problem is semantic: analyze finds it)"
  istioctl validate -f 05-observability/telemetry-tracing.yaml && echo "validate: telemetry-tracing.yaml OK"
else
  echo "(istioctl not on PATH: Istio resources not validated)"
fi
