# kubernetes_config_map_v1.this is the sole keystone resource for this standalone module.
# No child for_each collections exist here by design — `data` and `binary_data` are the
# resource's only repeating structures, and both are already flat maps rendered directly
# (per this suite's for_each-over-count convention: this module has no nested list/block needing
# a for_each-over-count remodel in the first place).
resource "kubernetes_config_map_v1" "this" {
 metadata {
 name = var.metadata.name
 namespace = var.metadata.namespace
 labels = var.metadata.labels
 annotations = var.metadata.annotations
 }

 # Always rendered (not a dynamic block): var.data carries a baked-in default ({}), so there is
 # no "unset" state to guard — an empty map here renders as a ConfigMap with no `data` entries,
 # matching the upstream API's own "empty ConfigMap" shape.
 data = var.data

 # Same reasoning as `data` above: var.binary_data defaults to {}, always rendered.
 binary_data = var.binary_data

 # immutable defaults to false, matching the Kubernetes API's own nil/unset default. Once true,
 # any further change to `data`/`binary_data` is rejected by the API at apply time, not by
 # Terraform at plan time — see variables.tf and this module's README Troubleshooting table.
 immutable = var.immutable
}
