# Istio Course: Example Repository

Hands-on examples for the **Istio** course at **https://rackmint.com/learn/istio/**.

The course covers Istio, the service mesh that adds traffic management, security, and observability to microservices without changing their code: the sidecar architecture,
installing with `istioctl` and with Helm, verifying and debugging a mesh, and observing it with Prometheus, Grafana, tracing, and Kiali. This repository gives you a small
three-tier demo app with real service-to-service traffic, plus scripts for each guide, so you can run everything instead of copying snippets from the page. Read the guide first;
use this repo to follow along.

## What's inside

| Folder | Course guide | What you'll run |
|--------|--------------|-----------------|
| [`01-architecture`](01-architecture) | Istio Architecture: Sidecars, the Data Plane, and the Control Plane | A tour of `istiod`, sidecars, the injection webhook, and issued certificates |
| [`02-install-istioctl`](02-install-istioctl) | Install Istio with istioctl and Enable Sidecar Injection | Install, namespace injection (1/1 → 2/2), manual `kube-inject`, uninstall |
| [`03-install-helm`](03-install-helm) | Install and Customize Istio with Helm | The three charts, values files, `helm upgrade` as the apply step |
| [`04-verify-debug`](04-verify-debug) | Verify and Debug an Istio Installation with istioctl | `analyze`, `validate`, `proxy-status`, and the missing-`app`-label gotcha |
| [`05-observability`](05-observability) | Observe Your Mesh: Prometheus, Grafana, Tracing, and Kiali | The sample add-ons, a traffic toggle, port-forwards, tracing wiring |
| [`apps`](apps) | (all) | The demo app: `loadgen → web → api → db`, plus the label examples |
| [`scripts`](scripts) | (all) | Create a cluster, download istioctl, clean up, validate |

## Prerequisites

- Docker and [kind](https://kind.sigs.k8s.io/) (or minikube), `kubectl`, and `curl`. **Give the cluster real resources**: at least 4 CPUs and 8 GB. Undersized clusters are the usual cause of
  Istio Pods stuck `Pending` or `CrashLoopBackOff`.
- Guide 03 also needs [`helm`](https://helm.sh/docs/intro/install/).
- Network access to download istioctl (`scripts/install-istioctl.sh`).

## Quick start

```bash
git clone https://github.com/<your-org>/istio-course.git
cd istio-course

./scripts/create-cluster.sh                 # kind cluster "istio-istioctl"
./scripts/install-istioctl.sh               # downloads istioctl + samples into .istio/ (ISTIO_VERSION=<v> to pin)
source scripts/env.sh                       # istioctl on PATH for this shell session

./02-install-istioctl/install.sh            # istioctl install --set profile=demo
./02-install-istioctl/inject-demo.sh        # deploy the app, label the namespace, watch 1/1 become 2/2
./01-architecture/explore.sh                # see the architecture on the live mesh
```

Then work through the guides in order using each folder's README. Use a separate cluster for the Helm install (`./scripts/create-cluster.sh istio-helm`).

## The demo app

[`apps/chain.yaml`](apps/chain.yaml): `loadgen → web → api → db` (nginx proxies and an echo server), every workload with an `app` and `version` label. It gives Kiali and the dashboards real traffic.
[`apps/no-app-label.yaml`](apps/no-app-label.yaml) is the deliberately mislabeled workload for guide 04, with [`no-app-label-fixed.yaml`](apps/no-app-label-fixed.yaml) as its fix.

## Good to know

- **Installing Istio changes nothing for existing workloads**: injection is a separate, explicit, per-namespace step, and only affects Pods created afterward.
- **The Istio Operator is gone** (deprecated in 1.23, removed in 1.24): customization is Helm values now (guide 03). `istioctl` still accepts an `IstioOperator`-format *file* as install input; that's a file, not the removed controller.
- **Versions.** Pin Istio with `ISTIO_VERSION` for both the download and Helm. If something doesn't match the guide, check Istio's docs for your version; resource kinds and add-on details vary across releases.
- **Sidecar mode only.** Ambient mode is out of scope (see guide 01).
- **Sample add-ons are for evaluation**, and 100% trace sampling is for the lab.
- **Never mesh system namespaces by accident**: label only the namespaces you intend (here `demo`).

## Validating

```bash
./scripts/validate.sh        # YAML and shell syntax; with istioctl on PATH, also istioctl validate on the Istio resources
```

## Cleaning up

```bash
./scripts/cleanup.sh                       # delete the demo namespaces
./scripts/cleanup.sh --cluster istio-istioctl      # ...and the kind cluster
```

## Feedback

Found a mistake or something that doesn't work? Open an issue or pull request, or send feedback
through the course at https://rackmint.com/learn/istio/.

## License

[MIT](LICENSE)
