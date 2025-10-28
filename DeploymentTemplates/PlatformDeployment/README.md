# Platform Infra deployment process

This pipeline helps us deploy Platform infrastructure in a simple and reliable way.

### Generic Infrastructure Release
- The pipeline has a `deploygeneric` parameter to first trigger a "Generic" infrastructure pipeline before everything else.
- THe process automatically uses the same branch you're currently deploying from
- To keep everything organized, we have a special wait task that:
Keeps track of all builds happening
Makes sure everything is complete before moving forward
If you need to cancel the pipeline, it will automatically cancel all related builds too
This helps keep everything in sync and prevents partial deployments
- We can modify the parameter JobsToDeploy to decide if we want to trigger any combination of Predeployment, Deployment and Deployment.

> **Important:** If you need to add some service to this new process read first next section "Platform Service Maintenance Process"

# Platform Service Maintenance Process

### PlatformDeployment Template
The maintenance process automatically manages services in the main pipeline template based on the root Services folder content:
- When a new service folder is created under the `Services` directory, it's automatically added to the `Services` parameter list
- All services are listed between `#__MaintenanceReplacement__` markers
- No manual editing of this section is needed

### Environment Variables Files
For environment variable files (like `DEV.yaml`, `TST.yaml`, etc.):

#### Adding New Services
The maintenance process automatically manages services in all .yml files under the EnvironmentVariables folder based on the root Services folder content:
- Each new service is automatically added with a default value of `false`
- Services are managed between `#__MaintenanceReplacement__` markers
- Environment teams can then enable needed services by setting them to `true`

#### Adding New Environments
To create a new environment:
1. Copy an existing environment file (e.g., `DEV.yaml`)
2. Rename it for your new environment
3. The maintenance process will:
 Detect the new file
 Add all current services automatically
 Keep it updated as new services are added

Note: Manual editing of service lists is not needed - the maintenance process handles this automatically.

# Running the Pipeline

### Pipeline Parameters
![Run Pipeline Interface](/images/run-pipeline-parameters.png)

When running the pipeline, you can configure:
- **Trigger Generic Stage first?** - Option to trigger infrastructure deployment
- **jobsToRun** - Select which parts of the deployment to run (All, Pre-Deployment, etc.)
- **Services** - List of services to include in the deployment
  You can remove services from this list if they shouldn't be deployed
  The default list shows all available services from the repository

### Service Configuration
- Environment files contain the default deployment configuration for each environment (What services should be deployed in each of them)
- For services set to `false` in the environment files:
  Ensure their value is set to `true` when creating RC_Branch
  If it is and unexpected run, they can be deployed separately using their individual pipelines or cherry pick that value to RC_Branch before run.
    
> **Important:** Environment variables are version controlled to ensure consistent deployments across environments. Any changes to service deployment settings should be properly tracked.

> **Note:** We need to implement a mechanism to override service settings at runtime. For now, services set to `false` must be deployed through their individual pipelines.