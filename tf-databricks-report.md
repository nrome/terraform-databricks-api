# `databricks_disable_legacy_access_setting` — Provider Version Comparison Report

## Does it exist in both versions? 

**Yes — it exists in both 1.82.0 and 1.109.0.**

The resource was introduced in provider version **1.72.0**, added to disable legacy access methods. Version 1.82.0 contains no delta by way of schema comparison or in changelogs (i.e., no revison, replacement, or rename) between 1.72.0 and 1.109.0, it's present in both versions. Version 1.109.0 was released in February 2026.

---

## Parameters

Resource parameter check (consistent across both versions):

| Parameter | Type | Description |
|---|---|---|
| `disable_legacy_access` (block) | Required | Contains a single `value` (bool) attribute — set to `true` to disable legacy access |
| `etag` | Optional (string) | Used internally for optimistic concurrency control during API updates; typically computed |
| `setting_name` | Optional (string) | The name of the setting; defaults to `"default"` |

### Target Resource Type Use Case

```hcl
resource "databricks_disable_legacy_access_setting" "this" {
  disable_legacy_access {
    value = true
  }
}
```

---

## Parameter Delta: 1.82.0 vs. 1.109.0

**No documented parameter changes.** Review of changes and release notes between v1.82.0 and v1.109.0 suggest no entries referencing any modification to `databricks_disable_legacy_access_setting`'s schema or parameters. Changelog entries for this resource are:

- It was **added in v1.72.0** to disable legacy access methods.
- **No subsequent changelog entry** mentions any schema, parameter, or behavioral change to this specific resource.

The resource's parameter set (`disable_legacy_access` block with `value`, plus optional `etag` and `setting_name`) is **stable across both versions**. It's safe to use same configuration in both versions.

