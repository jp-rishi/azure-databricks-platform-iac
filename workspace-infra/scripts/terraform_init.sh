#!/bin/bash

# Check if workspace name is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <workspace>"
    exit 1
fi

WORKSPACE=$1

# Select or create the workspace
terraform workspace select "$WORKSPACE" || terraform workspace new "$WORKSPACE"

# Define backend configuration parameters
RESOURCE_GROUP_NAME="card-dap-shared-rg"
STORAGE_ACCOUNT_NAME="carddapconfig"
CONTAINER_NAME="terraform-state"
KEY="databricks-platform-iac/workspaces/terraform.tfstate.d/$WORKSPACE/terraform.tfstate"

# Initialize Terraform with the backend configuration
terraform init \
    -backend-config="resource_group_name=${RESOURCE_GROUP_NAME}" \
    -backend-config="storage_account_name=${STORAGE_ACCOUNT_NAME}" \
    -backend-config="container_name=${CONTAINER_NAME}" \
    -backend-config="key=${KEY}" \
    -reconfigure

# Check if the corresponding .tfvars file exists
TFVARS_FILE="environments/${WORKSPACE}.tfvars"
if [ ! -f "$TFVARS_FILE" ]; then
    echo "Warning: No .tfvars file found for workspace '$WORKSPACE'."
    echo "Expected file: $TFVARS_FILE"
else
    echo "Using .tfvars file: $TFVARS_FILE"
fi
