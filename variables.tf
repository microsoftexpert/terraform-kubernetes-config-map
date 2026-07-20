variable "metadata" {
 description = <<-EOT
 Standard Kubernetes ObjectMeta for this ConfigMap. Shape:

 metadata = {
 name = string # required; DNS-1123 subdomain; force-new
 namespace = string # required; force-new (moving namespaces is destroy+create)
 labels = optional(map(string), {})
 annotations = optional(map(string), {})
 }

 Kubernetes-specific notes:
 - `name` has no Kubernetes API default and is force-new: there is no in-place rename for a
 ConfigMap. The Kubernetes API rejects a non-conforming DNS-1123 subdomain name at apply time;
 this is a format constraint Terraform's type system cannot express, so a bad name will `plan`
 clean and fail only at `apply`.
 - `namespace` is required (unlike `terraform-kubernetes-namespace`, which is cluster-scoped and has
 no `namespace` field at all) because a ConfigMap is namespaced — its name only has to be
 unique within one namespace. This module does not default `namespace` to any value; the
 caller must state it explicitly, normally as `terraform-kubernetes-namespace`'s `name` output.
 `namespace` is also force-new for the same underlying-API reason as `name`: moving a ConfigMap
 between namespaces is always a destroy + create, never a mutation.
 - `labels` and `annotations` default to an empty map — this module does not invent a
 Kubernetes-side default, since the API itself applies none on its own when they are unset.
 EOT

 type = object({
 name = string
 namespace = string
 labels = optional(map(string), {})
 annotations = optional(map(string), {})
 })

 nullable = false
}

variable "data" {
 description = <<-EOT
 Data contains the non-binary configuration data for this ConfigMap, rendered verbatim into
 `kubernetes_config_map_v1.data`. Shape:

 data = {
 "<key>" = "<value>"
 }

 Kubernetes-specific notes:
 - Each key must consist only of alphanumeric characters, `-`, `_`, or `.` — the Kubernetes API
 server enforces this at apply time; Terraform's type system cannot express the pattern
 constraint, so an invalid key will `plan` clean and fail only at `apply`.
 - Values holding non-UTF-8 byte sequences must go in `binary_data` instead — the Kubernetes API
 rejects a key present in both `data` and `binary_data` on the same ConfigMap.
 - This field is plain configuration, not Secret material — it is intentionally left
 non-`sensitive` in this module's schema (unlike `terraform-kubernetes-secret`'s `data`/
 `binary_data`, which are `sensitive = true`). Marking it sensitive here would misrepresent
 ConfigMap's role in this catalog as the non-secret configuration primitive.
 - Defaults to an empty map: a ConfigMap with neither `data` nor `binary_data` set is valid
 upstream (an empty ConfigMap), so this module does not force the caller to populate either.
 EOT

 type = map(string)
 default = {}

 nullable = false
}

variable "binary_data" {
 description = <<-EOT
 BinaryData contains base64-encoded binary configuration data for this ConfigMap, rendered
 verbatim into `kubernetes_config_map_v1.binary_data`. Shape:

 binary_data = {
 "<key>" = "<base64-encoded value>"
 }

 Kubernetes-specific notes:
 - Each value is expected to already be base64-encoded by the caller (e.g. via Terraform's own
 `filebase64()`/`base64encode()` functions) — the provider decodes/encodes it before/after
 sending it to the API server, matching upstream `kubernetes_config_map_v1` behavior.
 - Requires a 1.10+ API server and kubelet upstream; every cluster this catalog targets is well
 past that floor, so no additional gating is modeled here.
 - Keys here must not overlap with `data`'s keys — the Kubernetes API server enforces this
 mutual-exclusion at apply time, not at `plan` time.
 - This field is plain configuration, not Secret material — intentionally left non-`sensitive`
 in this module's schema, matching `data` above.
 - Defaults to an empty map for the same reason as `data`.
 EOT

 type = map(string)
 default = {}

 nullable = false
}

variable "immutable" {
 description = <<-EOT
 Immutable, if set to `true`, ensures that `data`/`binary_data` on this ConfigMap cannot be
 updated after creation — only `metadata` (labels/annotations) remains mutable. Defaults to
 `false`, matching the Kubernetes API's own documented default (unset/nil, which behaves as
 mutable).

 Kubernetes-specific notes:
 - Setting this `true` is a one-way trip enforced by the Kubernetes API server itself, not just
 this module: once an immutable ConfigMap exists, any further Terraform-side change to `data`
 or `binary_data` is rejected by the API at apply time (`plan` will show the change as an
 in-place update; `apply` will fail), because immutability is a cluster-side lock, not a
 Terraform-side one. The caller must destroy and recreate the ConfigMap (a new `metadata.name`
 is typically used, since Kubernetes itself has no "unlock" operation for an immutable
 ConfigMap) to change its contents once this is `true`.
 - Marking high-churn ConfigMaps immutable is a documented upstream performance recommendation
 (it reduces load on the API server's watch cache for values that never change), but it is not
 the safe default for this module because most ConfigMaps in this catalog back live workload
 configuration that legitimately changes over time — hence the `false` default here rather than
 following this library's usual "lock it down by default" posture. See this module's README
 "Design Principles" section for the rationale.
 EOT

 type = bool
 default = false

 nullable = false
}
