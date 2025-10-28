# Infrastructure Deployment Templates

This repository contains Azure DevOps pipeline templates for managing infrastructure deployments using Bicep templates. It demonstrates a structured approach to deploying and managing microservices-based products on Azure.

## Overview

The repository is organized to handle complete lifecycle management of Azure infrastructure, from deployment to deprovisioning, including disaster recovery and resource scaling operations.

### Products Structure

- **Product1** - A product consisting of multiple microservices (ServiceA through ServiceE)
- **Product2** - A product consisting of multiple microservices (ServiceF through ServiceJ)

Each product contains multiple microservices that can be deployed individually or as a complete platform.

## Main Template Categories

### DeploymentTemplates

#### StandardDeployment
Templates used to deploy a single microservice. Use these when you need to deploy or update an individual service within a product.

- `Product1StandardDeployment.yml`
- `Product2StandardDeployment.yml`

#### PlatformDeployment
Templates used to deploy all microservices that make up a complete product. Use these for full product deployments across environments.

- `Product1PlatformDeployment.yml`
- `Product2PlatformDeployment.yml`

#### SecondaryServicesDeployment
Templates for deploying services to a secondary region for disaster recovery purposes.

- `Product1SecondaryServicesDeployment.yml`
- `Product2SecondaryServicesDeployment.yml`

#### ScheduledDeployments
Contains scheduled deployment pipelines for automated deployment operations.

### ProceduresTemplates

#### DeprovisionResources
Templates to remove Azure resources from a specific microservice in a given environment.

- `Product1DeprovisionResources.yml`
- `Product2DeprovisionResources.yml`

#### Scaling
Templates that define schedules and logic to scale resources up or down based on environment needs.

- `Product2Scaling.yml`

#### ResourceGroupProtection
Templates to apply or remove locks on resources in specific environments to prevent accidental deletion or modification.

- `Product1ResourceGroupProtection.yml`
- `Product2ResourceGroupProtection.yml`

#### Maintenance
Templates for Azure DevOps maintenance operations.

### ResourceTemplates

Contains reusable Bicep templates and pipeline steps for individual Azure resource types:

- API Management
- App Insights
- App Service Plans
- App Services & Functions
- Automation Accounts
- Azure Batch
- Cache for Redis
- Cognitive Services
- Cosmos DB
- Event Grid
- Front Door
- Logic Apps
- Search Services
- Service Bus
- SignalR
- SQL Database & Servers
- Storage Accounts
- And more...

## Prerequisites

### Azure Resources
- **Azure Subscription(s)** - Active Azure subscriptions for target environments
- **Service Connections** - Configured in Azure DevOps for each environment
- **Bicep Template Specs** - Bicep templates uploaded to Azure Template Specs

### Azure DevOps
- **Azure DevOps Organization** with access to:
  - Pipelines
  - Variable Groups (managed by a separate repository)
  - Service Connections to Azure subscriptions

### Dependencies
- **Variable Groups Repository** - Separate repo that handles creation and updates of variable groups
- **PowerShell Functions Repository** - Separate repo containing reusable PowerShell functions used during deployments

## Usage

1. **Deploy a Single Microservice**: Use StandardDeployment templates
2. **Deploy Entire Product**: Use PlatformDeployment templates
3. **Setup Disaster Recovery**: Use SecondaryServicesDeployment templates
4. **Remove Resources**: Use DeprovisionResources templates
5. **Configure Auto-scaling**: Use Scaling templates
6. **Protect Environments**: Use ResourceGroupProtection templates

## Structure

```
Infrastructure/
├── DeploymentTemplates/
│   ├── StandardDeployment/      # Single microservice deployments
│   ├── PlatformDeployment/      # Full product deployments
│   ├── SecondaryServicesDeployment/  # DR region deployments
│   └── ScheduledDeployments/    # Automated deployments
├── ProceduresTemplates/
│   ├── DeprovisionResources/    # Resource removal
│   ├── Scaling/                 # Auto-scaling schedules
│   ├── ResourceGroupProtection/ # Environment locks
│   └── Maintenance/             # DevOps maintenance
├── ResourceTemplates/           # Reusable Bicep templates
└── Services/
    ├── Product1/                # Product1 microservices
    └── Product2/                # Product2 microservices
```

## Notes

- All pipelines are designed to work with Azure DevOps
- Bicep templates are stored in Azure Template Specs
- Variable groups are managed externally
- Service connections must be configured per environment (DEV, TST, UAT, STG, PRD)
