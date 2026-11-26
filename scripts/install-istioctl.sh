#!/usr/bin/env bash
# Downloads an Istio release (istioctl + the samples/ folder with the observability add-ons) into .istio/ (git-ignored).
#   ./scripts/install-istioctl.sh                       # latest
#   ISTIO_VERSION=<version> ./scripts/install-istioctl.sh   # pin the version you have tested
# Then, in each shell:  source scripts/env.sh
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .istio && cd .istio

curl -L https://istio.io/downloadIstio | ISTIO_VERSION="${ISTIO_VERSION:-}" sh -
DIR="$(ls -d istio-*/ | sort -V | tail -1)"
ln -sfn "${DIR%/}" current
echo
echo "Downloaded ${DIR%/}. Now:  source scripts/env.sh   then   istioctl version --remote=false"
