# 03 · Install and Customize Istio with Helm

Helm is Istio's officially recommended method for a production mesh you'll manage, version, and customize over time. Use a **separate cluster** from guide 02:

```bash
./scripts/create-cluster.sh istio-helm
ISTIO_VERSION=<version> ./03-install-helm/install.sh        # pin the version; the script lists chart versions if you omit it
```

## The Istio Operator is gone

Older tutorials describe an in-cluster **Istio Operator** (an `IstioOperator` resource reconciled by a controller). It was **deprecated in Istio 1.23 and removed in 1.24**.
What replaced it is Helm values: the settings that used to go in an `IstioOperator` (`spec.components`, `spec.meshConfig`) are now chart values applied with `helm install` /
`helm upgrade`. Treat the concept (customize in a file, apply, Istio reconciles) as valid, and translate the mechanism to Helm.

## Three charts, installed in order

| Release | Chart | Purpose |
|---------|-------|---------|
| `istio-base` | `istio/base` | CRDs and cluster-wide RBAC: must land first |
| `istiod` | `istio/istiod` | the control plane |
| `istio-ingressgateway` | `istio/gateway` | optional managed ingress (or egress) gateway |

```bash
kubectl get pods -n istio-system
helm list -n istio-system                                     # all three releases
```

## Customize with values

[`helm/istiod-values.yaml`](helm/istiod-values.yaml) (resource requests, `meshConfig.accessLogFile`) and [`helm/gateway-values.yaml`](helm/gateway-values.yaml). Discover everything configurable with
`helm show values istio/istiod > istiod-values.yaml`. Common changes: resource requests/limits, enabling an egress gateway, and mesh-wide settings under `meshConfig`.
Istio's [Helm installation documentation](https://istio.io/latest/docs/setup/install/helm/) is authoritative for which values map to which behavior in your version.

## Apply a change

```bash
kubectl create namespace demo && kubectl label namespace demo istio-injection=enabled
kubectl apply -n demo -f apps/chain.yaml
ISTIO_VERSION=<version> ./03-install-helm/upgrade-demo.sh      # flips accessLogFile off and on with helm upgrade
```

Same as any Helm upgrade: edit the values, re-run `helm upgrade`, Helm reconciles. There is no separate "apply the operator config" step.

## Reaching the ingress gateway on kind

kind has no cloud load balancer (the gateway values use `ClusterIP`). Use `kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80`.

## Uninstall

```bash
./03-install-helm/uninstall.sh
```

Unlike `istioctl uninstall --purge` (one command), Helm uninstalls each release individually, roughly in reverse order.
