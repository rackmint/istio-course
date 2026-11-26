# 04 · Verify and Debug an Istio Installation with istioctl

A misconfigured mesh often fails quietly: traffic doesn't route as expected, or a Pod never gets a sidecar you assumed it would. These commands catch problems early.
Needs Istio and the demo app from guide 02 (`source scripts/env.sh` first).

| Command | Checks | Script |
|---------|--------|--------|
| `istioctl analyze` | what's **live** in the cluster (`-n <ns>`, `-A`) | [`analyze-demo.sh`](analyze-demo.sh) |
| `istioctl validate -f file` | a **file**, before you apply it | [`validate-demo.sh`](validate-demo.sh) |
| `istioctl proxy-status` | is every sidecar in sync (`SYNCED`) or behind (`STALE`)? | [`proxy-demo.sh`](proxy-demo.sh) |
| `istioctl proxy-config routes/clusters/listeners <pod>` | what ONE sidecar is actually running | [`proxy-demo.sh`](proxy-demo.sh) |

```bash
./04-verify-debug/analyze-demo.sh      # an unlabeled namespace, a VirtualService with a nonexistent destination host, fixed and re-checked
./04-verify-debug/validate-demo.sh     # valid file passes, invalid file rejected, semantic problem slips past validate but not analyze
./04-verify-debug/proxy-demo.sh
```

`analyze` and `validate` catch different things: `validate` checks schema and field values of a file (`timeout: banana`); `analyze` catches problems in the **live configuration**
(a host that doesn't exist, a namespace not labeled when you clearly meant it to be, conflicting resources). Run `analyze` after **any** configuration change, not just when something is visibly broken.
Use `validate` the way you'd use `kubectl apply --dry-run`. Use `proxy-status` whenever a change doesn't seem to be taking effect somewhere specific.

## The `app` label: easy to miss, breaks visualization silently

Istio, and tools built on it like Kiali, rely on an `app` label on Deployments and Services to identify workloads. Without it **nothing breaks loudly**: Pods deploy, sidecars inject, traffic flows.
What silently stops working is anything keyed on that label: Kiali's graph won't render the connection correctly, and some traffic-management and telemetry features behave unpredictably.

```bash
./04-verify-debug/app-label-demo.sh              # deploys a workload with no app label next to the healthy app
./04-verify-debug/find-missing-app-label.sh demo # lists Deployments/Services missing it
# ./05-observability/install-addons.sh, then compare "orphan" with the other nodes in Kiali's graph
./04-verify-debug/fix-app-label.sh               # selector is immutable, so the fix recreates the Deployment with app in the selector
```

If a mesh otherwise looks healthy but observability shows a confusing or incomplete picture, missing `app` labels are one of the first things to check, precisely because the failure gives no error.

## A reasonable habit

`analyze` after any change, `validate` before applying anything new, `proxy-status` when a change isn't taking effect. None catch everything (Istio's configuration surface is large),
but together they catch the errors that are both common and tedious to debug by staring at YAML. Envoy's raw view of what `proxy-config` prints is covered in the Envoy course in this series.
