// Allocate GPU slots on the main container. Kubernetes defaults requests to match limits
// for extended resources, so limits alone is sufficient.
output "resource_limits" {
  value = [
    {
      name  = "nvidia.com/gpu"
      value = tostring(var.gpu_count)
    }
  ]
}

// Pin pods to the connected GPU node pool.
output "node_selectors" {
  value = [
    for name, value in local.node_selector : {
      name  = name
      value = value
    }
  ]
}

// GKE automatically taints GPU nodes with `nvidia.com/gpu=present:NoSchedule`.
output "tolerations" {
  value = [
    {
      key                = "nvidia.com/gpu"
      operator           = "Exists"
      value              = null
      effect             = "NoSchedule"
      toleration_seconds = null
    }
  ]
}

// One replica per GPU node (max_skew=1 across hostnames). The pod label selector is
// injected by the app module from its match_labels.
output "topology_spread_constraints" {
  value = !var.spread ? [] : [
    {
      max_skew           = 1
      topology_key       = "kubernetes.io/hostname"
      when_unsatisfiable = "DoNotSchedule"
    }
  ]
}
