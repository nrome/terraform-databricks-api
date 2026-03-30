#!/usr/bin/env bash
# Run time notes: 
#   chmod +x compare_databricks_versions.sh
#   ./compare_databricks_versions.sh
set -euo pipefail

OLD_VERSION="1.82.0"
NEW_VERSION="1.109.0"
PROVIDER="registry.terraform.io/databricks/databricks"
RESOURCE="databricks_disable_legacy_access_setting"

WORKDIR="databricks_compare"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "Set Terraform configs..."

create_tf() {
  local dir=$1
  local version=$2

  mkdir -p "$dir"
  cat > "$dir/main.tf" <<EOF
terraform {
  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = "$version"
    }
  }
}
provider "databricks" {}
EOF
}

create_tf "old" "$OLD_VERSION"
create_tf "new" "$NEW_VERSION"

echo "Init Terraform..."

(cd old && terraform init -input=false >/dev/null)
(cd new && terraform init -input=false >/dev/null)

echo "Export schemas..."

(cd old && terraform providers schema -json > schema.json)
(cd new && terraform providers schema -json > schema.json)

echo "Compile resource lists..."

jq -r ".provider_schemas[\"$PROVIDER\"].resource_schemas | keys | sort" old/schema.json > old_resources.json
jq -r ".provider_schemas[\"$PROVIDER\"].resource_schemas | keys | sort" new/schema.json > new_resources.json

echo "Compute resource-level delta."

jq -n \
  --slurpfile old old_resources.json \
  --slurpfile new new_resources.json \
'
{
  added: ($new[0] - $old[0]),
  removed: ($old[0] - $new[0])
}
' > resource_diff.json

echo "Extract target schemas..."

jq ".provider_schemas[\"$PROVIDER\"].resource_schemas[\"$RESOURCE\"]" old/schema.json > old_resource.json
jq ".provider_schemas[\"$PROVIDER\"].resource_schemas[\"$RESOURCE\"]" new/schema.json > new_resource.json

echo "Extract attribute blocks..."

jq '.block.attributes' old_resource.json > old_attrs.json
jq '.block.attributes' new_resource.json > new_attrs.json

echo "Build attribute delta"

jq -n \
  --slurpfile old old_attrs.json \
  --slurpfile new new_attrs.json \
'
def keys_sorted(x): (x | keys | sort);

{
  added_attributes: (keys_sorted($new[0]) - keys_sorted($old[0])),
  removed_attributes: (keys_sorted($old[0]) - keys_sorted($new[0])),

  modified_attributes:
    [ keys_sorted($old[0])[]
      | select($new[0][.] != null)
      | select($old[0][.] != $new[0][.])
      | {
          name: .,
          old: $old[0][.],
          new: $new[0][.]
        }
    ]
}
' > attribute_diff.json

echo "Detect breaking delta"

jq -n \
  --slurpfile r resource_diff.json \
  --slurpfile a attribute_diff.json \
'
{
  breaking_changes: {
    removed_resources: $r[0].removed,
    removed_attributes: $a[0].removed_attributes,

    stricter_attributes:
      ($a[0].modified_attributes
        | map(
            select(
              (.old.required == false and .new.required == true)
              or (.old.optional == true and .new.optional == false)
            )
          )
      )
  }
}
' > breaking_changes.json

echo ""
echo "Package complete"
echo ""
echo "Examine output:"
echo " - resource_diff.json"
echo " - attribute_diff.json"
echo " - breaking_changes.json"