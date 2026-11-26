# 01 · Istio Architecture: Sidecars, the Data Plane, and the Control Plane

Istio adds traffic management, security, and observability without touching application code because of how it splits the work.

| Half | What it is | Does |
|------|-----------|------|
| **Data plane** | every Envoy sidecar | actually carries requests: encrypts, retries, splits traffic, emits telemetry |
| **Control plane** | `istiod` (in `istio-system`) | pushes configuration to sidecars, acts as the certificate authority, tracks services and distributes policy |

The app still binds to its port and makes calls exactly as before; the sidecar sits transparently in the path. TLS, retries, timeouts, load balancing, and
authorization move out of code and into configuration.

## See it on a live mesh

This guide is conceptual; once Istio is installed (guide 02) you can look at each piece:

```bash
source scripts/env.sh
./01-architecture/explore.sh
```

It shows `istiod`, the `2/2` READY counts that mean a sidecar is present, the injection webhook, `istioctl proxy-status`, and the certificates istiod issued
to a sidecar. Istio translates your intent (a VirtualService, say) into Envoy's native configuration; if you're curious what that looks like, the Envoy course
in this series covers it.

## Sidecar injection is a separate, explicit step

Installing Istio changes nothing about running workloads. Label a namespace (`istio-injection=enabled`) and Pods created *afterward* get a sidecar at creation
time; existing Pods must be recreated. This opt-in-per-namespace design avoids meshing system namespaces nobody wanted a sidecar in. Guide 02 does it hands-on.

## A note on ambient mode

Everything here is Istio's sidecar mode. **Ambient mode** is a sidecar-less alternative (a per-node `ztunnel` plus per-namespace waypoint proxies) aimed at lowering
per-workload overhead. It's out of scope for this series; the traffic-management and security concepts carry over, but interception mechanics differ.
See Istio's documentation if you're evaluating it.
