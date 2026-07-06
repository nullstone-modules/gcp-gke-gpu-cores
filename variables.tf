variable "app_metadata" {
  description = <<EOF
Nullstone automatically injects metadata from the app module into this module through this variable.
This variable is a reserved variable for capabilities.
EOF

  type    = map(string)
  default = {}
}

variable "gpu_count" {
  type        = number
  default     = 1
  description = <<EOF
The number of GPU slots (`nvidia.com/gpu`) to allocate to each pod.
On a time-sliced node pool, each slot is a share of a physical GPU
(a node advertises `accelerator_count * max_shared_clients_per_gpu` slots).
EOF

  validation {
    condition     = var.gpu_count >= 1
    error_message = "gpu_count must be at least 1."
  }
}

variable "spread" {
  type        = bool
  default     = true
  description = <<EOF
When true (default), replicas are spread across GPU nodes via a topology spread constraint
(max_skew=1 on kubernetes.io/hostname, DoNotSchedule). With `replicas: 2` on 2 nodes, this
places one replica per node so a single node failure or drain never takes down all replicas.
Set false to let the scheduler pack replicas freely.
EOF
}
