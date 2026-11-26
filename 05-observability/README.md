# 05 · Observe Your Mesh: Prometheus, Grafana, Tracing, and Kiali

Every sidecar already generates detailed metrics and trace data as a side effect of handling traffic. What's missing is somewhere to send, store, and look at it.
Needs Istio (guide 02) and the demo app, with the demo namespace meshed.

| Add-on | For |
|--------|-----|
| **Prometheus** | scrapes and stores sidecar metrics: request rates, error rates, latencies |
| **Grafana** | pre-built Istio dashboards over that Prometheus data |
| **Tracing backend** (Jaeger here; Zipkin or OpenTelemetry-based elsewhere) | a single request's full path across services, to see *where* a slowdown occurred |
| **Kiali** | Istio's console: a live topology graph, plus inspecting (and in places editing) mesh config |

## Install the sample add-ons

```bash
./05-observability/install-addons.sh           # kubectl apply -f <istio>/samples/addons
kubectl get pods -n istio-system
```

These manifests are for evaluation: modest default resources, storage, and retention. A real deployment would run Prometheus and Grafana with their own sized configuration (see the Prometheus and Grafana courses).

## Look at the mesh

```bash
./05-observability/traffic.sh on               # the load generators keep traffic flowing: loadgen -> web -> api -> db
./05-observability/open-kiali.sh               # http://localhost:20001  -> Graph -> namespace demo
./05-observability/open-grafana.sh             # http://localhost:3000   -> Dashboards -> Istio
```

None of the add-ons are exposed outside the cluster by default, hence the port-forwards.

## Why Kiali's graph might look wrong or empty

1. **Missing `app` labels.** Kiali builds its graph from that label; unlabeled workloads carry traffic fine but can't be identified and connected. Reproduce it:
   `./04-verify-debug/app-label-demo.sh`, compare the `orphan` workload with the others in the graph, then `./04-verify-debug/fix-app-label.sh`.
2. **No traffic yet.** The graph reflects *observed* traffic over a time window. Try `./05-observability/traffic.sh off`, wait, and see the graph empty out; `on` brings it back.

## Tracing (an addition to the guide)

The guide covers installing the add-ons; getting traces to flow also needs the sidecars pointed at the collector, and the add-on version/tracing configuration varies by Istio release.
This repo includes a wiring that follows Istio's documented pattern; check Istio's distributed-tracing docs for your version.

```bash
./05-observability/enable-tracing.sh           # istioctl installs: registers the jaeger provider + a mesh-wide Telemetry resource
kubectl rollout restart deploy -n demo
./05-observability/open-tracing.sh             # http://localhost:16686 -> service "web", find a trace through web -> api -> db
```

For Helm installs apply [`tracing-helm-values.yaml`](tracing-helm-values.yaml) with `helm upgrade`, then [`telemetry-tracing.yaml`](telemetry-tracing.yaml). 100% sampling is for the lab only.

## Treat the sample install as a starting point

Once you can see your mesh and understand what each tool shows, replace the bundled samples with properly configured, independently managed installations rather than relying on `samples/addons` indefinitely.
