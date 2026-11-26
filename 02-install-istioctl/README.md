# 02 · Install Istio with istioctl and Enable Sidecar Injection

`istioctl` is the fastest way to a running mesh, which makes it the right start for learning (guide 03's Helm install is better for a production mesh you'll manage long-term).

## Before you install: cluster resources

The control plane and gateways need real CPU and memory. Give Docker at least 4 CPUs / 8 GB, or on minikube `minikube start --cpus=4 --memory=8192`.
Undersized resources are a common cause of Pods stuck `Pending` or `CrashLoopBackOff` on a first install; rule that out first.

```bash
./scripts/create-cluster.sh                      # kind cluster "istio-istioctl"
./scripts/install-istioctl.sh                    # downloads istioctl + samples into .istio/ (ISTIO_VERSION=<v> to pin)
source scripts/env.sh                            # puts istioctl on PATH for THIS shell session only
istioctl version --remote=false
```

(`source scripts/env.sh` only affects the current shell; add the `export PATH` it prints to your profile if you want istioctl in every terminal.)

## Install and confirm

```bash
./02-install-istioctl/install.sh                 # istioctl install --set profile=demo -y, then kubectl get pods -n istio-system
```

The `demo` profile installs `istiod` plus ingress and egress gateways with light resource settings; production installs typically start from the leaner `default` profile
(guide 03). `istioctl profile list` shows what's available. **Installing Istio changed nothing about existing workloads**: no sidecars until you enable injection.

## Enable sidecar injection for a namespace

```bash
./02-install-istioctl/inject-demo.sh
```

It deploys [`apps/chain.yaml`](../apps/chain.yaml) (`loadgen → web → api → db`) into an **unlabeled** namespace (READY `1/1`), labels it with
`istio-injection=enabled` (existing Pods still `1/1`), restarts the Deployments, and shows `2/2`. The label only affects Pods created afterward. A meshed Pod shows an `istio-init` container
(configures interception) and an `istio-proxy` container alongside your own; in recent Istio versions `istio-proxy` is a native sidecar listed under init containers.

```bash
kubectl describe pod <pod-name> -n demo
./01-architecture/explore.sh                     # now the architecture guide's pieces are all visible
```

## Inject a single workload manually

```bash
./02-install-istioctl/manual-inject-demo.sh
# istioctl kube-inject -f apps/standalone.yaml | kubectl apply -n mixed -f -
```

The namespace `mixed` has no label, yet the Pod is `2/2`. Use this for a namespace with mixed meshed and unmeshed workloads.

## Uninstall

```bash
./02-install-istioctl/uninstall.sh               # istioctl uninstall --purge -y, delete istio-system
```

`--purge` removes everything the install added, including resources from profiles other than the active one.
