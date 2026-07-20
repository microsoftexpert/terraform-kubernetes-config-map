# SCOPE.md — terraform-kubernetes-config-map

## Design intent
Wraps a single `kubernetes_config_map_v1` keystone resource so a caller can provision a namespaced
ConfigMap with a typed, validated `metadata` object and plain `data`/`binary_data` maps, without
hand-writing the resource block. This is a standalone, namespace-scoped configuration primitive —
there is no Pod-spec-bearing child collection and no `for_each` pattern in this module; `data` and
`binary_data` are already flat maps rendered directly.

## In scope
- `kubernetes_config_map_v1` (single, keystone `this`)

## Out of scope / consumed by reference
- Secret payload material is out of scope for this module by design — see `terraform-kubernetes-secret`
  for Secret creation. ConfigMap is this catalog's non-secret configuration primitive; its `data`/
  `binary_data` fields are intentionally left non-`sensitive`.
- No workload, RBAC, or networking resource is created here; this module's sole job is the ConfigMap
  object that workload modules (Deployment, StatefulSet, DaemonSet, Job, CronJob) consume by name via
  `env_from`/volume `config_map` sources.
- The namespace this ConfigMap lives in is not created here — it is consumed by reference from
  `terraform-kubernetes-namespace`'s `name` output (recommended authoring order position 1 precedes this
  module's position 3).

## Consumes
| Input | Type | Source module |
|---|---|---|
| `metadata.namespace` | `string` | `terraform-kubernetes-namespace` (`name` output) |

## 🔑 Required RBAC Permissions
Namespaced `Role` (bound via `RoleBinding`) granting `get, list, watch, create, update, patch,
delete` on `configmaps` (core API group, no group prefix), scoped to the target namespace, for the
Terraform execution identity. `kubernetes_config_map_v1` is a namespaced object, so a `Role`/
`RoleBinding` pair is sufficient — a `ClusterRole` is not required unless the same identity also
manages ConfigMaps across many namespaces in one binding, which is a caller-side aggregation
decision, not a requirement of this module.

## Kubernetes Prerequisites
The target namespace (`metadata.namespace`) must already exist — either created by a preceding
`terraform-kubernetes-namespace` call in the same run/state, or pre-existing on the cluster. Terraform
does not validate namespace existence at `plan` time; a reference to a namespace that does not yet
exist `plan`s clean and fails only at `apply` with a "namespaces \"<ns>\" not found" error. Beyond a
reachable cluster and a working provider `exec`/`config_path`/static-credential configuration at the
caller's root module, this module has no dependency on any CRD or admission controller —
`kubernetes_config_map_v1` is a core, always-present API object on every conformant cluster.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform resource id (namespace/name) — **primary_output** | any module cross-referencing this ConfigMap |
| `uid` | Kubernetes API server UID, survives a Terraform-side replace | audit/observability tooling |
| `name` | `metadata.name` | workload modules (Deployment, StatefulSet, DaemonSet, Job, CronJob) as `env_from`/volume `config_map` references |
| `namespace` | `metadata.namespace` | callers confirming the ConfigMap and its consuming workload share a namespace |
| `labels` | rendered `metadata.labels` map | callers verifying applied labels |
| `annotations` | rendered `metadata.annotations` map | callers verifying applied annotations |
| `data` | rendered `data` map | callers/tests confirming applied configuration values |
| `immutable` | whether `immutable = true` was set | callers/CI checks confirming update-in-place is still possible |

## Provider gotchas
- `metadata.name` and `metadata.namespace` are both force-new — there is no in-place rename and no
  in-place namespace move for a ConfigMap in the Kubernetes API, so either change is always destroy +
  create.
- `immutable = true` is a one-way trip enforced by the Kubernetes API server: once set, any further
  Terraform-side change to `data`/`binary_data` is rejected at `apply` time, not caught at `plan`
  time.
- `data` and `binary_data` keys must not overlap — the Kubernetes API server enforces this
  mutual-exclusion at apply time; Terraform's type system cannot express it.
- A Pod consuming this ConfigMap via `envFrom`/`env.valueFrom.configMapKeyRef` will not see a
  `data` update until the Pod is recreated — environment variables resolve once at container start.
  A Pod mounting it as a volume eventually sees the update via kubelet's periodic sync, with no
  restart required. This distinction is invisible to Terraform, which only tracks the ConfigMap
  object, not consuming Pods.

## Design decisions
No `for_each` child collection exists because `kubernetes_config_map_v1`'s only repeating structures
are `data` and `binary_data`, which are already flat `map(string)` fields in the upstream schema —
there is no nested list/block requiring the map-keyed-by-name remodel this library applies to Pod
template children (containers, volumes, env). `immutable` defaults to `false` rather than following
this library's usual lock-it-down posture, because most ConfigMaps in this catalog back live
workload configuration that legitimately changes over time; a caller with a genuinely static
ConfigMap opts into `immutable = true` explicitly.
