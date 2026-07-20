# ☸️ Kubernetes **ConfigMap** Terraform Module

> Provisions a single namespaced Kubernetes ConfigMap (`kubernetes_config_map_v1`) with a typed,
> validated `metadata` object and plain `data`/`binary_data` maps — the non-secret configuration
> primitive nearly every workload module in this catalog consumes by name. Targets
> `hashicorp/kubernetes ~> 3.2`.

## Badge row

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC)
![Provider](https://img.shields.io/badge/kubernetes-~%3E3.2-326CE5)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1_keystone-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-1A2C4E)

## 🧩 Overview

- Manages exactly one `kubernetes_config_map_v1` keystone resource named `this`.
- Exposes a typed `metadata` object (`name`, `namespace`, `labels`, `annotations`) — `namespace` is
 required, since a ConfigMap is namespaced (unlike `terraform-kubernetes-namespace`, which is
 cluster-scoped and has no `namespace` field at all).
- Exposes the resource's real `data`, `binary_data`, and `immutable` arguments, confirmed against
 the live provider schema for `kubernetes_config_map_v1`.
- Does **not** mark `data`/`binary_data` `sensitive` — ConfigMap is this catalog's non-secret
 configuration primitive; Secret payload material belongs to `terraform-kubernetes-secret`.
- Has no `for_each` child collection: `data` and `binary_data` are already flat `map(string)` fields
 in the upstream schema, so there is no nested list/block to remodel.

> 💡 **Why it matters:** nearly every workload module in this catalog (Deployment, StatefulSet,
> DaemonSet, Job, CronJob) consumes this module's `name` output via `env_from.config_map_ref.name`
> or a Pod-spec volume's `config_map.name` — this module is a near-universal dependency, recommended
> authoring order position 3, right after the namespace and before the RBAC trio and workload
> modules.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 NS["terraform-kubernetes-namespace"]:::sibling
 CM["terraform-kubernetes-config-map"]:::thisModule
 K8SCM["Kubernetes ConfigMap (cluster object)"]:::keystone

 NS -->|"name to metadata.namespace"| CM
 CM -->|"creates"| K8SCM

 CM -->|"name to env_from.config_map_ref.name"| DEP["terraform-kubernetes-deployment"]:::sibling
 CM -->|"name to env_from.config_map_ref.name"| STS["terraform-kubernetes-stateful-set"]:::sibling
 CM -->|"name to volume.config_map.name"| DS["terraform-kubernetes-daemon-set"]:::sibling
 CM -->|"name to env_from.config_map_ref.name"| JOB["terraform-kubernetes-job"]:::sibling
 CM -->|"name to env_from.config_map_ref.name"| CJ["terraform-kubernetes-cron-job"]:::sibling

 classDef thisModule fill:#326CE5,color:#FFFFFF,stroke:#1A2C4E,stroke-width:2px
 classDef keystone fill:#1A2C4E,color:#FFFFFF,stroke:#1A2C4E,stroke-width:2px
 classDef sibling fill:#E8EAED,color:#1A2C4E,stroke:#9AA5B1,stroke-width:1px
```

*Validated via the Mermaid Chart MCP before embedding (`valid: true`).* The diagram shows only a
representative slice of downstream consumers — in practice every workload module with a Pod
template can reference this module's `name` output via `env_from` or a `config_map` volume source.

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph MOD["terraform-kubernetes-config-map"]
 META["var.metadata: name, namespace, labels, annotations"]
 DATA["var.data"]
 BDATA["var.binary_data"]
 IMM["var.immutable"]
 RES["kubernetes_config_map_v1.this"]:::keystone
 META --> RES
 DATA --> RES
 BDATA --> RES
 IMM --> RES
 end

 style MOD fill:#326CE5,color:#FFFFFF,stroke:#1A2C4E,stroke-width:2px

 RES -->|"id"| OUT_ID["output: id"]:::io
 RES -->|"uid"| OUT_UID["output: uid"]:::io
 RES -->|"name"| OUT_NAME["output: name"]:::io
 RES -->|"namespace"| OUT_NS["output: namespace"]:::io
 RES -->|"labels"| OUT_LABELS["output: labels"]:::io
 RES -->|"annotations"| OUT_ANNOT["output: annotations"]:::io
 RES -->|"data"| OUT_DATA["output: data"]:::io
 RES -->|"immutable"| OUT_IMM["output: immutable"]:::io

 OUT_NAME -->|"consumed as env_from/volume config_map reference"| SIB["sibling modules: deployment, stateful-set, daemon-set, job, cron-job"]:::sibling

 classDef keystone fill:#1A2C4E,color:#FFFFFF,stroke:#1A2C4E,stroke-width:2px
 classDef io fill:#F5F6F7,color:#1A2C4E,stroke:#9AA5B1,stroke-width:1px
 classDef sibling fill:#E8EAED,color:#1A2C4E,stroke:#9AA5B1,stroke-width:1px
```

*Validated via the Mermaid Chart MCP before embedding (`valid: true`).*

**Resource inventory:** 1 resource (`kubernetes_config_map_v1.this`), no nested `dynamic` blocks, no
`for_each` child collections — `data` and `binary_data` are rendered as flat maps directly.

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/kubernetes` | `~> 3.2` (installed during validation: `3.2.1`) |
| Provider configuration | None in this module — the caller configures cluster auth (`host`/`exec`/`config_path`) at the root module |

**Schema notes that bite** (verified against the live `hashicorp/kubernetes ~> 3.2` provider schema
for `kubernetes_config_map_v1`):

- `metadata.name` and `metadata.namespace` are both force-new — there is no in-place rename and no
 in-place namespace move for a ConfigMap. Either change is always destroy + create.
- `immutable` is optional, defaults to `nil` upstream (mutable). Once a caller sets it `true`, the
 Kubernetes API server itself rejects any further `data`/`binary_data` change — this surfaces as an
 `apply`-time failure, not a `plan`-time one, because the provider schema does not mark
 `data`/`binary_data` `ForceNew`.
- `data` and `binary_data` are both plain `Map of String` — the schema has no enum-shaped or
 boolean-shaped nested block anywhere in this resource, unlike `service.spec.type` or
 `restart_policy` on other modules in this catalog. There is no `validation {}` block in this
 module's `variables.tf` for the same reason the Namespace module has none: no closed value set
 exists here for the type system to guard.
- The resource's schema defines no `timeouts` block at all (unlike `kubernetes_namespace_v1`, which
 defines a `delete` timeout) — this module does not invent one, per this suite's convention of
 modeling only what the resource's schema actually defines.
- `data`/`binary_data` key format (`alphanumeric`, `-`, `_`, `.`) and the mutual-exclusion of keys
 between the two maps are both enforced by the Kubernetes API server at apply time, not by
 Terraform's type system at plan time.

## 🔑 Required RBAC Permissions

Namespaced `Role` (bound via `RoleBinding`) granting `get, list, watch, create, update, patch,
delete` on `configmaps` (core API group, no group prefix), scoped to the target namespace, for the
Terraform execution identity. `kubernetes_config_map_v1` is a namespaced object, so a `Role`/
`RoleBinding` pair is sufficient — no `ClusterRole` is required. See `SCOPE.md`.

## Kubernetes Prerequisites

The target namespace (`metadata.namespace`) must already exist — either created by a preceding
`terraform-kubernetes-namespace` call in the same run/state, or pre-existing on the cluster. A reference
to a namespace that does not yet exist `plan`s clean and fails only at `apply` with a "namespaces
\"<ns>\" not found" error. No CRD or admission controller dependency exists for this resource. See
`SCOPE.md`.

## 📁 Module Structure

```
terraform-kubernetes-config-map/
├── providers.tf # Terraform/provider version pins; no provider "kubernetes" {} block
├── variables.tf # metadata, data, binary_data, immutable
├── main.tf # kubernetes_config_map_v1.this
├── outputs.tf # id, uid, name, namespace, labels, annotations, data, immutable
├── README.md # this file
├── SCOPE.md # RBAC, prerequisites, consumes/emits, provider gotchas
└── examples/
```

## ⚙️ Quick Start

The caller configures the `kubernetes` provider block (including `exec` auth) before invoking this
module — this module never configures its own provider.

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "member-services-config"
    namespace = "member-services"
  }

  data = {
    "LOG_LEVEL" = "info"
  }
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `metadata.namespace` | `string` | `terraform-kubernetes-namespace` (`name` output) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform resource id (namespace/name) — **primary_output** | any module cross-referencing this ConfigMap |
| `uid` | Kubernetes API server UID, survives a Terraform-side replace | audit/observability tooling |
| `name` | `metadata.name` | workload modules (Deployment, StatefulSet, DaemonSet, Job, CronJob) as `env_from.config_map_ref.name`/volume `config_map.name` |
| `namespace` | `metadata.namespace` | callers confirming this ConfigMap and its consuming workload share a namespace |
| `labels` | rendered `metadata.labels` map | callers verifying applied labels |
| `annotations` | rendered `metadata.annotations` map | callers verifying applied annotations |
| `data` | rendered `data` map | callers/tests confirming applied configuration values |
| `immutable` | whether `immutable = true` was set | callers/CI checks confirming update-in-place is still possible |

## 📚 Example Library

<details><summary><strong>1 · Minimal ConfigMap</strong></summary>

The smallest valid call — only `metadata.name` and `metadata.namespace` are required.

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "reporting-config"
    namespace = "reporting"
  }
}
```

> ℹ️ `data`, `binary_data` default to `{}` and `immutable` defaults to `false` — this produces an
> empty, mutable ConfigMap, which is a valid upstream shape.
</details>

<details><summary><strong>2 · ConfigMap with plain text data</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "lending-platform-config"
    namespace = "loan-origination"
  }

  data = {
    "LOG_LEVEL"     = "info"
    "FEATURE_FLAGS" = "new-underwriting-flow=false"
  }
}
```
</details>

<details><summary><strong>3 · ConfigMap with labels and annotations</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "member-portal-config"
    namespace = "member-portal"
    labels = {
      "team" = "digital-services"
    }
    annotations = {
      "owner" = "digital-services@financialpartners.com"
    }
  }

  data = {
    "SESSION_TIMEOUT_MINUTES" = "15"
  }
}
```
</details>

<details><summary><strong>4 · Whole config file as a single data entry</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "risk-analytics-config"
    namespace = "risk-analytics"
  }

  data = {
    "app-settings.yml" = file("${path.module}/files/app-settings.yml")
  }
}
```

> 💡 The Kubernetes API treats a `data` key like `app-settings.yml` as an ordinary map key — it is
> the consuming Pod's volume mount that turns it into a file on disk, not this module.
</details>

<details><summary><strong>5 · Binary data via filebase64</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "batch-processing-config"
    namespace = "batch-processing"
  }

  binary_data = {
    "template.bin" = filebase64("${path.module}/files/template.bin")
  }
}
```

> ℹ️ `binary_data` values must already be base64-encoded by the caller — the provider
> decodes/encodes them to/from the API server, matching upstream `kubernetes_config_map_v1`
> behavior.
</details>

<details><summary><strong>6 · Mixed data and binary_data</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "core-banking-adjacent-config"
    namespace = "core-banking-adjacent"
  }

  data = {
    "LOG_LEVEL" = "warn"
  }

  binary_data = {
    "cert-bundle.der" = filebase64("${path.module}/files/cert-bundle.der")
  }
}
```

> ⚠️ `data` and `binary_data` keys must not overlap — the Kubernetes API server rejects an overlap
> at `apply` time, not at `plan` time.
</details>

<details><summary><strong>7 · Immutable ConfigMap for static reference data</strong></summary>

```hcl
module "region_lookup_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "region-lookup-v1"
    namespace = "risk-analytics"
  }

  data = {
    "regions.json" = file("${path.module}/files/regions.json")
  }

  immutable = true
}
```

> 🔒 Once applied, any further Terraform-side change to `data`/`binary_data` on this ConfigMap is
> rejected by the Kubernetes API server at `apply` time. This module's naming convention embeds a
> version suffix (`-v1`) so a caller needing new content creates `region-lookup-v2` rather than
> mutating this one — see Troubleshooting.
</details>

<details><summary><strong>8 · Explicit empty data and binary_data (defaults made visible)</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "sandbox-config"
    namespace = "sandbox"
  }

  data        = {}
  binary_data = {}
}
```

> ℹ️ Identical in effect to Example 1 — `map(string)` defaulting to `{}` means an omitted field and
> an explicit `{}` render the same ConfigMap.
</details>

<details><summary><strong>9 · Multiple environment-suffixed ConfigMaps</strong></summary>

```hcl
module "app_config_dev" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "payments-config-dev"
    namespace = "payments-dev"
  }

  data = {
    "LOG_LEVEL" = "debug"
  }
}

module "app_config_prod" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "payments-config-prod"
    namespace = "payments-prod"
  }

  data = {
    "LOG_LEVEL" = "info"
  }
}
```
</details>

<details><summary><strong>10 · Multiple ConfigMaps via a caller-side for_each</strong></summary>

This module itself has no `for_each` child collection, but the caller can wrap the module call in a
`for_each` to provision a set of ConfigMaps from one map.

```hcl
locals {
  service_configs = {
    orders   = { log_level = "info" }
    invoices = { log_level = "warn" }
    payments = { log_level = "info" }
  }
}

module "service_configs" {
  source   = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"
  for_each = local.service_configs

  metadata = {
    name      = "${each.key}-config"
    namespace = "shared-services"
  }

  data = {
    "LOG_LEVEL" = each.value.log_level
  }
}
```
</details>

<details><summary><strong>11 · GitOps ownership tracking annotations</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "argocd-managed-config"
    namespace = "argocd-managed-workloads"
    annotations = {
      "argocd.argoproj.io/sync-wave" = "-1"
    }
  }

  data = {
    "SETTINGS" = "default"
  }
}
```

> ℹ️ This module only sets the annotation string. It does not model any ArgoCD-specific behavior —
> that behavior lives entirely in the cluster-side ArgoCD controller, not in this module.
</details>

<details><summary><strong>12 · Reference to a namespace that does not yet exist — plan succeeds, apply fails</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "orphan-config"
    namespace = "not-yet-created-namespace"
  }
}
```

> ⚠️ `terraform validate` and `terraform plan` both succeed — Terraform has no live-cluster read for
> a namespace's existence when the ConfigMap resource is only being created, not yet in state. The
> Kubernetes API server rejects this at `apply` time with a "namespaces \"not-yet-created-namespace\"
> not found" error.
</details>

<details><summary><strong>13 · Invalid data key — plan succeeds, apply fails</strong></summary>

```hcl
module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "bad-key-config"
    namespace = "sandbox"
  }

  data = {
    "invalid key with spaces" = "value" # invalid: only alphanumeric, '-', '_', '.' are allowed
  }
}
```

> ⚠️ `data` key format is a Kubernetes API constraint, not a Terraform type constraint — this
> `plan`s clean and fails only at `apply` with an "Invalid value" admission error.
</details>

<details><summary><strong>14 · Attempting to update data on an immutable ConfigMap — plan shows update, apply fails</strong></summary>

```hcl
# Assumes "region-lookup-v1" from Example 7 already exists with immutable = true.
module "region_lookup_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "region-lookup-v1"
    namespace = "risk-analytics"
  }

  data = {
    "regions.json" = file("${path.module}/files/regions-updated.json") # changed content
  }

  immutable = true
}
```

> ⚠️ `terraform plan` shows this as an ordinary in-place `data` update, because the provider schema
> does not mark `data`/`binary_data` `ForceNew`. The Kubernetes API server rejects the change at
> `apply` time because `immutable = true` locks the object cluster-side. Create a new
> `metadata.name` (e.g. `region-lookup-v2`) instead of trying to mutate this one.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — Namespace, ConfigMap, and a Deployment consuming it</strong></summary>

```hcl
module "namespace" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-namespace.git?ref=v1.0.0"

  metadata = {
    name = "member-services"
    labels = {
      "pod-security.kubernetes.io/enforce" = "restricted"
    }
  }
}

module "app_config" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-config-map.git?ref=v1.0.0"

  metadata = {
    name      = "member-services-config"
    namespace = module.namespace.name
  }

  data = {
    "LOG_LEVEL"  = "info"
    "API_REGION" = "us-east-1"
  }
}

module "app_deployment" {
  source = "git::https://github.com/microsoftexpert/terraform-kubernetes-deployment.git?ref=v1.0.0"

  metadata = {
    name      = "member-services-api"
    namespace = module.namespace.name
  }

  containers = {
    api = {
      image = "registry.internal/member-services-api:1.4.0"
      env_from = {
        config = { config_map_ref = { name = module.app_config.name } }
      }
      resources = {
        requests = { cpu = "100m", memory = "128Mi" }
        limits   = { cpu = "500m", memory = "256Mi" }
      }
    }
  }
}
```

> 💡 `module.app_config.name` is consumed directly as `containers.api.env_from.config.config_map_ref.name`
> by the Deployment module — this module never creates the Deployment that mounts it; it only emits
> the `name` a workload module's `env_from`/volume `config_map` source refers to.
</details>

## 📥 Inputs

| Variable | Type | Default | Required |
|---|---|---|---|
| `metadata` | `object({ name = string, namespace = string, labels = optional(map(string), {}), annotations = optional(map(string), {}) })` | — (`name`, `namespace` required) | yes |
| `data` | `map(string)` | `{}` | no |
| `binary_data` | `map(string)` | `{}` | no |
| `immutable` | `bool` | `false` | no |

<details><summary>Full <code>object</code> schemas</summary>

```hcl
variable "metadata" {
  type = object({
    name        = string
    namespace   = string
    labels      = optional(map(string), {})
    annotations = optional(map(string), {})
  })
  nullable = false
}

variable "data" {
  type     = map(string)
  default  = {}
  nullable = false
}

variable "binary_data" {
  type     = map(string)
  default  = {}
  nullable = false
}

variable "immutable" {
  type     = bool
  default  = false
  nullable = false
}
```

No `validation {}` blocks are present in `variables.tf`. This is a deliberate consequence of
this suite's convention that `validation {}` is reserved for closed enum value sets the type system can't
express — `kubernetes_config_map_v1`'s live schema (confirmed against the live provider schema) has no
enum-shaped or boolean-enum-shaped argument anywhere in it. `data`/`binary_data` key format is a
regex/format rule, not a closed value set, and is documented in the `data`/`binary_data` variable
descriptions and in Example 13 rather than enforced with a `validation` block.
</details>

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | Terraform resource id (namespace/name) — **primary_output** | no |
| `uid` | Kubernetes API server UID | no |
| `name` | `metadata.name` | no |
| `namespace` | `metadata.namespace` | no |
| `labels` | rendered `metadata.labels` map | no |
| `annotations` | rendered `metadata.annotations` map | no |
| `data` | rendered `data` map | no |
| `immutable` | whether `immutable = true` was set | no |

No output in this module carries Secret data, so none is marked `sensitive` — this is a deliberate
contrast with `terraform-kubernetes-secret`'s `data` output.

## 🧠 Architecture Notes

- `metadata.name` and `metadata.namespace` are both force-new — confirmed against the live schema.
 There is no rename primitive and no cross-namespace move primitive in the Kubernetes API for a
 ConfigMap, so either change is always destroy + create.
- This resource has no `for_each`-eligible child collection; `main.tf` is a flat renderer with no
 `dynamic` blocks, because `data` and `binary_data` are already flat `map(string)` fields in the
 upstream schema — there is no nested list/block to remodel into a keyed map, unlike the Pod
 template children in the composite workload modules.
- `data`, `binary_data`, and `immutable` are all rendered unconditionally (not wrapped in `dynamic`
 blocks) because each variable carries a baked-in default (`{}` or `false`) guaranteeing the value
 is never null — there is no "unset" state to guard against.
- `immutable = true` is a cluster-side lock, not a Terraform-side one: `terraform plan` will show a
 `data`/`binary_data` change on an immutable ConfigMap as an ordinary in-place update, and only
 `apply` against the live API server reveals the rejection.
- A Pod that mounted this ConfigMap as a volume eventually sees a `data` update via kubelet's
 periodic sync interval; a Pod that consumed it via `envFrom`/`env.valueFrom.configMapKeyRef` will
 not see the change until the Pod is recreated. Terraform has no visibility into either behavior —
 it only tracks the ConfigMap object, never the consuming Pod's runtime state.
- `terraform destroy` on a ConfigMap this module manages does not cascade to consuming workloads —
 unlike a Namespace destroy, a ConfigMap destroy simply leaves any Pod that references it with a
 missing `envFrom`/volume source at the Pod's next restart or admission.

## 🧱 Design Principles

Rows from this suite's secure-defaults convention applicable to this module:

| Concern | Insecure default (upstream API) | This module's default | Opt-out |
|---|---|---|---|
| Secret payload in module variables | N/A | This module deliberately does **not** apply the Secret-handling posture to `data`/`binary_data` — ConfigMap is this catalog's non-secret configuration primitive, so both fields are left non-`sensitive` by design, in contrast to `terraform-kubernetes-secret` | n/a — callers with Secret material use `terraform-kubernetes-secret`, never this module, regardless of any toggle |

No other secure-defaults table row applies directly to this module — Pod-spec security defaults
(`run_as_non_root`, `allow_privilege_escalation`, etc.), Service exposure, RBAC scope, and
resource-request/limit requirements all belong to sibling workload modules that consume this
module's `name` output, not to the ConfigMap object itself. `immutable` defaults to `false` rather
than following this library's usual lock-it-down posture, documented above under Architecture Notes
and in `SCOPE.md`'s Design decisions section, because most ConfigMaps in this catalog back live
workload configuration that legitimately changes over time.

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin `?ref=v1.0.0` in every `source =` line — never a branch. This library is plan-only: a human
applies from CI after review, and no step in authoring this module ever runs `terraform apply`.

## 🧪 Testing

`terraform validate` and `terraform fmt -check` prove HCL syntax, required-field presence, and
`object` type conformance offline — for example, that `metadata.name` and `metadata.namespace` are
both present and strings. They cannot catch: whether the target namespace actually exists on the
target cluster (apply time only, see Kubernetes Prerequisites), whether `data`/`binary_data` key
format conforms to the Kubernetes API's character-set rule (apply time only, see Example 13),
whether the Terraform execution identity's RBAC actually permits `create` on `configmaps` in the
target namespace (apply time only, see 🔑 Required RBAC Permissions), or whether an `immutable`
ConfigMap's content change will be rejected (apply time only, see Example 14).

## 💬 Example Output

```
$ terraform output
annotations = {}
data = {
 "API_REGION" = "us-east-1"
 "LOG_LEVEL" = "info"
}
id = "member-services/member-services-config"
immutable = false
labels = {}
name = "member-services-config"
namespace = "member-services"
uid = "7c2a4e91-8b3d-4f6a-9e2c-1d5f8a3b6c40"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `terraform apply` fails with `namespaces "<ns>" not found` | `metadata.namespace` references a namespace that does not exist on the target cluster and was not created earlier in the same run | Ensure a `terraform-kubernetes-namespace` module call (or an out-of-band namespace) precedes this module and that its `name` output feeds `metadata.namespace`; `terraform plan` cannot catch this in advance (see Example 12) |
| `terraform apply` fails with `field is immutable` or a similar rejection on `data`/`binary_data` | `immutable = true` was set on a previous apply of this ConfigMap, and this apply attempts to change `data`/`binary_data` | The Kubernetes API server locks an immutable ConfigMap's data cluster-side; create a new `metadata.name` (e.g. bump a version suffix) instead of mutating this one — see Example 14 |
| `terraform plan` shows a ConfigMap replacement (destroy + create) that was not expected | `metadata.name` or `metadata.namespace` was changed — both fields are force-new with no in-place rename or namespace move in the underlying Kubernetes API | Confirm this is intentional; consuming workloads referencing the old name/namespace will need to be updated separately, since a ConfigMap destroy does not cascade to or update consumers |
| A Deployment/Job/CronJob consuming this ConfigMap via `envFrom` does not pick up a `data` change after `terraform apply` succeeds | Environment variables sourced via `envFrom`/`env.valueFrom.configMapKeyRef` are resolved once at container start; Terraform has no visibility into running Pod state | Trigger a Pod restart on the consuming workload (e.g. a rolling restart of the Deployment) — this is expected Kubernetes behavior, not a Terraform or module defect |
| `terraform apply` succeeds and the ConfigMap exists, but a Pod referencing it via `env_from`/volume is never admitted or never becomes Ready | An admission controller or webhook is rejecting the consuming Pod spec at the API server — Terraform cannot preview this during `plan`, since it only tracks the ConfigMap object, not the Pod | Check `kubectl describe` on the rejected/unready Pod for the admission or readiness-probe error; adjust the consuming workload module, not this module |
| A namespace containing this ConfigMap is stuck in `Terminating` and `terraform destroy` on the namespace hangs | A finalizer on some resource inside the namespace (not necessarily this ConfigMap) never resolves | This is a namespace-level failure mode, not specific to this module — see `terraform-kubernetes-namespace`'s Troubleshooting table for the finalizer-patch recovery step |
| `terraform plan` on a Deployment consuming this module's `name` output repeatedly shows an unexpected `spec.replicas` diff | An `HorizontalPodAutoscaler` targeting the same Deployment is rewriting `spec.replicas` outside Terraform's control — unrelated to this ConfigMap module, but commonly noticed alongside it in the same composition | Apply `lifecycle { ignore_changes = [spec[0].replicas] }` on the Deployment resource, per this suite's provider-wide schema notes; this module has no `replicas` field to fix |

## 🔗 Related Docs

- [`kubernetes_config_map_v1` provider docs](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/config_map_v1)
- `SCOPE.md` (this module) — RBAC permissions, prerequisites, consumes/emits, provider gotchas
- `terraform-kubernetes-namespace` — supplies this module's `metadata.namespace` input via its `name`
 output
- `terraform-kubernetes-secret` — the Secret-payload counterpart to this module; use it instead when the
 configuration data is sensitive
- `terraform-kubernetes-deployment`, `-stateful-set`, `-daemon-set`, `-job`, `-cron-job` — workload
 modules consuming this module's `name` output via `env_from`/volume `config_map` sources
