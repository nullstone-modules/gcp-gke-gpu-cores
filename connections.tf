// The app's cluster namespace; used to verify the GPU node pool belongs to the same cluster
// the app deploys into.
data "ns_app_connection" "cluster_namespace" {
  name     = "cluster-namespace"
  contract = "cluster-namespace/gcp/k8s:gke"
}

data "ns_app_connection" "node_pool" {
  name     = "node-pool"
  contract = "block/gcp/node-pool:gke"
}

locals {
  app_cluster_name = data.ns_app_connection.cluster_namespace.outputs.cluster_name

  node_pool_cluster_name = try(data.ns_app_connection.node_pool.outputs.cluster_name, "")
  node_selector          = data.ns_app_connection.node_pool.outputs.node_selector
}

check "node_pool_in_same_cluster" {
  assert {
    condition     = local.node_pool_cluster_name == "" || local.node_pool_cluster_name == local.app_cluster_name
    error_message = "The connected GPU node pool belongs to cluster \"${local.node_pool_cluster_name}\" but this app deploys to cluster \"${local.app_cluster_name}\". Connect a node pool from the app's cluster."
  }
}
