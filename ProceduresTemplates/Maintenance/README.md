# Infrastructure Maintenance Pipeline

This pipeline automatically maintains and updates infrastructure configurations across the repository. It runs when changes are made to the Services folder or the StandardDeployment\StandardDeployment template.
It has been configured to run before merging a PR to develop.

## Main Functions

### 1. Update YAML Templates
The first task updates the main YAML configuration files:
- Scans the Services [Services](/Services) folder to identify all available services
- Updates the [Standard deployment template](/DeploymentTemplates/StandardDeployment/StandardDeployment\StandardDeployment.yml) with current services
- Updates the [Product1 deployment template](/DeploymentTemplates/GatewayDeployment/GatewayDeployment.yml) with current services
- All changes are automatically committed with message "MAINTENANCE: Update Main YAML files and variables[skip ci]"

### 2. Update Product1 Environment Files
The second task manages Product1-specific configurations:
- Scans all .yaml and .yml files in the [EnvironmentVariables folder](/DeploymentTemplates/GatewayDeployment/EnvironmentVariables) and updates each environment file with current services list.
- Maintains Product1 deployment configurations
- Changes are automatically committed with message "MAINTENANCE: Update Product1 YAML files [skip ci]"

### 3. Pipeline Management
The final task handles Azure DevOps pipeline setup:
- Creates or updates pipelines for each service in the Services folder
- Modifies the templates used by the Service in the [Services folder](/Services) based on [Standard deployment template](/DeploymentTemplates/StandardDeployment/StandardDeployment\StandardDeployment.yml)
- Removes any pipeline definitions for services that no longer exist
- Ensures all services have an up-to-date pipeline configuration

> **Important:** Do not modify Services templates manually, modify first any of the files under [DeploymentTemplates](/DeploymentTemplates/StandardDeployment). If this is not enough reach to Emilio, please 