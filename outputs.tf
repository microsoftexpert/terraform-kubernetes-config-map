output "id" {
 description = "Terraform-assigned resource id for this ConfigMap (namespace/name). primary_output."
 value = kubernetes_config_map_v1.this.id
}

output "uid" {
 description = "Kubernetes API server UID for this ConfigMap. Survives a Terraform-side replace, unlike `id`; useful for cross-referencing with kubectl or audit logs."
 value = kubernetes_config_map_v1.this.metadata[0].uid
}

output "name" {
 description = "metadata.name of this ConfigMap. This is the value nearly every workload module in this catalog (Deployment, StatefulSet, DaemonSet, Job, CronJob) consumes as containers[*].env_from[*].config_map_ref.name or a Pod-spec volume's config_map.name — this module is a near-universal dependency."
 value = kubernetes_config_map_v1.this.metadata[0].name
}

output "namespace" {
 description = "metadata.namespace of this ConfigMap. Consumers referencing this ConfigMap by name must already be scheduled into the same namespace — the Kubernetes API has no cross-namespace ConfigMap reference."
 value = kubernetes_config_map_v1.this.metadata[0].namespace
}

output "labels" {
 description = "The rendered metadata.labels map as applied to this ConfigMap."
 value = kubernetes_config_map_v1.this.metadata[0].labels
}

output "annotations" {
 description = "The rendered metadata.annotations map as applied to this ConfigMap."
 value = kubernetes_config_map_v1.this.metadata[0].annotations
}

output "data" {
 description = "The rendered `data` map as applied to this ConfigMap. Not sensitive — ConfigMap is this catalog's non-secret configuration primitive (contrast with terraform-kubernetes-secret's sensitive `data` output)."
 value = kubernetes_config_map_v1.this.data
}

output "immutable" {
 description = "Whether this ConfigMap was created with `immutable = true`. Useful for a caller composing this module's output into documentation or CI checks that need to know whether further `data`/`binary_data` changes will be rejected at apply time."
 value = kubernetes_config_map_v1.this.immutable
}
