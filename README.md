# gcp-gke-gpu-cores

Nullstone capability that allocates GPU cores to a GKE app (`gcp-gke-service` 0.12.0+) and
schedules it onto a GPU node pool created by `gcp-gke-gpu-node-pool`.

Attaching this capability to an app:

- adds `nvidia.com/gpu: <gpu_count>` to the main container's resource limits,
- pins pods to the connected GPU node pool via its node selector,
- tolerates GKE's automatic `nvidia.com/gpu=present:NoSchedule` GPU taint,
- (optionally) spreads replicas one-per-node across GPU nodes.

Removing the capability removes all of the above, yielding a clean GPU-less deployment.

## Connections

- `cluster-namespace` — `cluster-namespace/gcp/k8s:gke`
  - The app's namespace; used to verify the node pool belongs to the app's cluster.
- `node-pool` — `block/gcp/node-pool:gke`
  - The GPU node pool to schedule onto (see `gcp-gke-gpu-node-pool`).

## Inputs

- `gpu_count: number` — default `1`
  - GPU slots per pod. On a time-sliced pool, each slot is a share of a physical GPU.
- `spread: bool` — default `true`
  - Spread replicas across GPU nodes (`max_skew=1` on `kubernetes.io/hostname`, `DoNotSchedule`).
    With `replicas: 2` on 2 nodes this places one replica per node.

## VRAM budgeting with time-slicing

GKE time-slicing shares GPU **compute**, not memory — every pod sees the full GPU with no
memory isolation. Budget VRAM explicitly: the sum of VRAM fractions of all pods sharing a
physical GPU must stay **at or below 0.90**. For example, 3 vLLM models sharing one 96GB GPU
each set `--gpu-memory-utilization 0.30`.

## Zero-disruption rolling deploys

For GPU apps on a full node pool (no free GPU slots for a surge pod), configure the app with:

```hcl
rolling_update_strategy = {
  max_surge       = "0"
  max_unavailable = "1"
}
```

This rolls pods in place one at a time. The app module's PodDisruptionBudget
(`minAvailable = replicas - 1`, emitted when `replicas >= 2`) prevents voluntary disruptions
(node drains, pool upgrades) from taking down the last ready replica. Model servers that drain
long-running requests should also raise `termination_grace_seconds` on the app.
