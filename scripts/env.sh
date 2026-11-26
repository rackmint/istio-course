# Source this (don't run it): puts the downloaded istioctl on PATH for the current shell session only.
#   source scripts/env.sh
ISTIO_COURSE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
export ISTIO_DIR="$ISTIO_COURSE_ROOT/.istio/current"
export PATH="$ISTIO_DIR/bin:$PATH"
command -v istioctl >/dev/null && istioctl version --remote=false || echo "istioctl not found: run ./scripts/install-istioctl.sh first"
