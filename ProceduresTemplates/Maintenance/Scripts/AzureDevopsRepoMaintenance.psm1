function Add-GitChange {
    param (
        [Parameter(Mandatory = $true)]
        [string]$FilePath
    )

    try {
        Write-Host "Adding file: $FilePath"
        git add $FilePath
    }
    catch {
        Write-Host "##[error]Failed to add changes: $_"
        
    }
}

function Get-ServicesFromFolder {
    param (
        [Parameter(Mandatory = $true)]
        [string]$RepositoryPath,
        [Parameter(Mandatory = $true)]
        [string]$ParentFolder
    )
 
    Write-Host "`nStarting to get services from folder..."
    Write-Host "Repository Path: $RepositoryPath"
    Write-Host "Parent Folder: $ParentFolder"
 
    # Construct the full path to the parent folder in the repository
    $fullPath = Join-Path -Path $RepositoryPath -ChildPath $ParentFolder
    Write-Host "Full path constructed: $fullPath"
 
    # Verify the path exists
    if (-not (Test-Path -Path $fullPath)) {
        Write-Host "##[error]The specified path does not exist: $fullPath"
        return
    }
    Write-Host "Path verification successful"
 
    # Get all directories in the parent folder
    Write-Host "`nFetching all service directories..."
    $services = Get-ChildItem -Path $fullPath -Directory | Where-Object { $_.Name -ne '_ServicesEnvironmentVariables' }
    
    # Log found services
    Write-Host "`nFound $($services.Count) services:"
    foreach ($service in $services) {
        Write-Host "- $($service.Name)"
    }
 
    Write-Host "`nCompleted service directory scan"
    
    # Return the collection of service folders
    return $services.Name
}

function Update-BuildDefinitionQueue {
    param (
        [Parameter(Mandatory = $true)]
        [string]$CollectionUri,
        
        [Parameter(Mandatory = $true)]
        [string]$Project,
        
        [Parameter(Mandatory = $true)]
        [int]$DefinitionId,
        
        [Parameter(Mandatory = $true)]
        [hashtable]$Headers,

        [Parameter(Mandatory = $true)]
        [int]$QueueId,

        [Parameter(Mandatory = $true)]
        [string]$QueueName,

        [Parameter(Mandatory = $true)]
        [int]$PoolId
    )
    
    Write-Host "##[section]Updating default pool."
    
    try {
        # Get current definition
        $definitionUrl = "$CollectionUri/$Project/_apis/build/definitions/$($DefinitionId)?api-version=7.0"
        $definition = Invoke-RestMethod -Uri $definitionUrl -Method Get -Headers $Headers
        
        # Add queue property
        Add-Member -InputObject $definition -MemberType NoteProperty -Name "queue" -Value @{
            id     = $QueueId
            name   = $QueueName
            url    = "$CollectionUri/_apis/build/Queues/$QueueId"
            pool   = @{
                id   = $PoolId
                name = $QueueName
            }
        } -Force

        # Convert and update definition
        $jsonBody = $definition | ConvertTo-Json -Depth 100
        $updateUrl = "$CollectionUri/$Project/_apis/build/definitions/$($DefinitionId)?api-version=7.0"
        $response = Invoke-RestMethod -Uri $updateUrl -Method Put -Body $jsonBody -ContentType "application/json" -Headers $Headers

        return $response.queue
    }
    catch {
        Write-Error "Failed to update build definition: $_"
        throw
    }
}

# Original pipeline creation function
function New-AzureDevOpsPipeline {
    param (
        [Parameter(Mandatory = $true)]
        [string]$CollectionUri,
        [Parameter(Mandatory = $true)]
        [string]$ProjectName,
        [Parameter(Mandatory = $true)]
        [string]$PipelineName,
        [Parameter(Mandatory = $true)]
        [string]$PipelineFolder,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath,
        [Parameter(Mandatory = $true)]
        [string]$RepositoryId,
        [Parameter(Mandatory = $true)]
        [string]$Pool
    )
 
    Write-Host "`n=== Starting Pipeline Creation Process ==="
    Write-Host "Project: $ProjectName"
    Write-Host "Pipeline Name: $PipelineName"
    Write-Host "Pipeline Folder: $PipelineFolder"
    Write-Host "YAML Path: $YamlFilePath"
 
    # Set up headers for API calls
    $headers = @{
        "Content-Type" = "application/json"
        Authorization  = "Bearer $($env:SYSTEM_ACCESSTOKEN)"
    }
 
    # Check for existing pipeline
    Write-Host "`nChecking if pipeline '$PipelineName' already exists..."
    $apiUrl = "$CollectionUri/$ProjectName/_apis/build/definitions?path=$ParentFolder&name=$PipelineName&api-version=7.1"
    Write-Host "Checking URL: $apiUrl"
    $existingPipeline = Invoke-RestMethod -Uri $apiUrl -Method Get -Headers $headers
 
    if ($existingPipeline.count -gt 0) {
        Write-Host "##[warning]Pipeline '$PipelineName' already exists. Skipping creation."
        return
    }
 
    # Create pipeline definition
    Write-Host "`nPreparing pipeline definition for '$PipelineName'..."
    $pipelineDefinition = @{
        name          = $PipelineName
        folder        = $PipelineFolder
        configuration = @{
            type       = 'yaml'
            path       = $YamlFilePath
            repository = @{
                type = "azureReposGit"
                id   = $RepositoryId
            }
        }
    }
 
    # Create the pipeline
    Write-Host "Creating pipeline..."
    $apiUrl = "$CollectionUri/$ProjectName/_apis/pipelines?api-version=7.1"
    Write-Host "Creation URL: $apiUrl"

    $newPipeline = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body ($pipelineDefinition | ConvertTo-Json -Depth 10)
    $newPipeline
    Write-Host "##[section]Pipeline '$PipelineName' created successfully."

    Update-BuildDefinitionQueue `
        -CollectionUri $CollectionUri `
        -Project $ProjectName `
        -DefinitionId $newPipeline.id `
        -Headers $headers `
        -QueueId 992 `
        -QueueName "WEUP-VSTSB" `
        -PoolId 54
    
 
}
 
function Remove-UnusedServicesDefinition {
    param (
        [Parameter(Mandatory = $true)]
        [string]$CollectionUri,
        [Parameter(Mandatory = $true)]
        [string]$ProjectName,
        [Parameter(Mandatory = $true)]
        [string]$RepositoryId,
        [Parameter(Mandatory = $true)]
        [string]$ParentFolder,
        [Parameter(Mandatory = $true)]
        [string[]]$ExistingServices
    )
 
    Write-Host "`n=== Starting Pipeline Cleanup Process ==="
    Write-Host "Project: $ProjectName"
    Write-Host "Parent Folder: $ParentFolder"
    Write-Host "Number of Existing Services: $($ExistingServices.Count)"
 
    # Validate parent folder
    if ([string]::IsNullOrWhiteSpace($ParentFolder)) {
        Write-Host "##[error]ParentFolder parameter cannot be empty or null."
        throw "`nParentFolder parameter cannot be empty or null."
    }
 
    # Set up headers for API calls
    $headers = @{
        "Content-Type" = "application/json"
        Authorization  = "Bearer $($env:SYSTEM_ACCESSTOKEN)"
    }
 
    # Fetch existing pipelines
    Write-Host "`nFetching all pipelines in folder '$ParentFolder'..."
    $apiUrl = "$CollectionUri/$ProjectName/_apis/build/definitions?path=$ParentFolder&api-version=7.1"
    Write-Host "API URL: $apiUrl"
    
    try {
        $allDefinitions = Invoke-RestMethod -Uri $apiUrl -Method Get -Headers $headers
        Write-Host "Found $($allDefinitions.value.Count) total pipeline definitions"
    }
    catch {
        Write-Host "##[error]Failed to fetch pipeline definitions: $_"
        throw
    }
 
    # Process each pipeline
    Write-Host "`nChecking for unused pipelines..."
    $deletedCount = 0
    $skippedCount = 0
 
    foreach ($definition in $allDefinitions.value) {
        $definitionName = $definition.name
        Write-Host "`nProcessing pipeline: $definitionName"
 
        if ($ExistingServices -notcontains $definitionName) {
            Write-Host "Pipeline '$definitionName' is unused - preparing for deletion..."
            $deleteUrl = "$CollectionUri/$ProjectName/_apis/build/definitions/$($definition.id)?api-version=7.1"
            
            try {
                Invoke-RestMethod -Uri $deleteUrl -Method Delete -Headers $headers
                Write-Host "##[section]Successfully deleted pipeline: $definitionName"
                $deletedCount++
            }
            catch {
                Write-Host "##[error]Failed to delete pipeline $definitionName : $_"
                throw
            }
        }
        else {
            Write-Host "Pipeline '$definitionName' is in use - skipping"
            $skippedCount++
        }
    }
 
    Write-Host "`n=== Cleanup Summary ==="
    Write-Host "Total pipelines processed: $($allDefinitions.value.Count)"
    Write-Host "Pipelines deleted: $deletedCount"
    Write-Host "Pipelines retained: $skippedCount"
    Write-Host "=== Pipeline Cleanup Process Completed ===`n"
}

function Get-ServiceYamlTemplate {
    param (
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )

    Write-Host "Reading YAML template from file: $YamlFilePath"
    return Get-Content -Path $YamlFilePath -Raw
}

function Update-ServiceYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Service,
        [Parameter(Mandatory = $true)]
        [string]$YamlContent,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )

    Write-Host "`nUpdating YAML template for service $service"
    
    $serviceValuesPattern = '#__MaintenanceReplacement__([\s\S]*?)__MaintenanceReplacement__'
    $serviceValuesReplacement = "- name: Service`r`n  type: string`r`n  default: '$Service'`r`n  values:`r`n    - $Service`r`n"      
    $updatedYaml = $YamlContent -replace $serviceValuesPattern, $serviceValuesReplacement

    Write-Host "Writing updated YAML to file: $YamlFilePath"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline

    Add-GitChange -FilePath $YamlFilePath
    return $updatedYaml
}

function Update-deploymentVarsYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Service,
        [Parameter(Mandatory = $true)]
        [string]$DeploymentVariablesPath,
        [Parameter(Mandatory = $true)]
        [string]$YamlContent,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )
    Write-Host "`nUpdating YAML template for service $Service"
    
    # Import the YAML file content
    $yamlVarsContent = Get-Content -Path $DeploymentVariablesPath -Raw | ConvertFrom-Yaml
    $variableNames = $yamlVarsContent.variables.Keys | Sort-Object


    # Serialize the deploymentVariables object to YAML format
    $deploymentVariablesYaml = @"
#__MaintenanceVarsReplacement__
- name: deploymentVariables
  displayName: Deployment variables. Modify only when Fully custom deployment has been selected.
  type: object
  default:
$(($variableNames | ForEach-Object { "    $($_): false" }) -join "`n")
#__MaintenanceVarsReplacement__
"@
    # Replace the placeholder in the YAML content
    $serviceValuesPattern = '#__MaintenanceVarsReplacement__([\s\S]*?)#__MaintenanceVarsReplacement__'
    $updatedYaml = $YamlContent -replace $serviceValuesPattern, $deploymentVariablesYaml.Trim()

    Write-Host "Writing updated YAML to file: $YamlFilePath"
    Write-Host "$updatedYaml"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline
    
    Add-GitChange -FilePath $YamlFilePath
}

function Update-StandardMainYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Services,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )

    $serviceYamlTemplate = Get-ServiceYamlTemplate -YamlFilePath $YamlFilePath
    
    Write-Host "##[section]Updating main YAML template with all the services in folder"
    $serviceValuesPattern = '#__MaintenanceReplacement__([\s\S]*?)#__MaintenanceReplacement__'
    $serviceValuesReplacement = "#__MaintenanceReplacement__`n- name: Service`r`n  type: string`r`n  default: '$($Services[0])'`r`n  values:`r`n    - $($Services -join "`r`n    - ")`n#__MaintenanceReplacement__"
    $updatedYaml = $serviceYamlTemplate -replace $serviceValuesPattern, $serviceValuesReplacement

    Write-Host "Writing updated YAML to main file: $YamlFilePath. Content:`n"
    Write-Host "$updatedYaml"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline

    Add-GitChange -FilePath $YamlFilePath
}

function Update-PlatformMainYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Services,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )

    $serviceYamlTemplate = Get-ServiceYamlTemplate -YamlFilePath $YamlFilePath
    
    Write-Host "##[section]Updating main YAML template with all the services in folder"
    $serviceValuesPattern = '#__MaintenanceReplacement__([\s\S]*?)#__MaintenanceReplacement__'
    $serviceValuesReplacement = @"
#__MaintenanceReplacement__
- name: Services
  type: object
  default: 
$($Services | Where-Object { $_ -notlike "*Generic*" } | ForEach-Object { "    - name: $_" } | Join-String -Separator "`r`n")
- name: ServicesWaitFirst
  type: object
  default: 
$($Services | Where-Object { $_ -like "*Generic*" } | ForEach-Object { "    - name: $_" } | Join-String -Separator "`r`n")
#__MaintenanceReplacement__
"@    
    $updatedYaml = $serviceYamlTemplate -replace $serviceValuesPattern, $serviceValuesReplacement

    Write-Host "Writing updated YAML to main file: $YamlFilePath. Content:`n"
    Write-Host "$updatedYaml"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline

    Add-GitChange -FilePath $YamlFilePath
}

function Update-EnvironmentVariablesYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Services,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath,
        [Parameter(Mandatory = $true)]
        [string]$defaultValue
    )

    $serviceYamlTemplate = Get-Content -Path $YamlFilePath -Raw
    
    Write-Host "`nUpdating environment variables YAML for: $YamlFilePath"
    $serviceValuesPattern = '#__MaintenanceReplacement__([\s\S]*?)#__MaintenanceReplacement__'
    
    # Extract current values
    $currentValues = @{}
    if ($serviceYamlTemplate -match $serviceValuesPattern) {
        $currentSection = $matches[1]
        $currentSection -split "`n" | ForEach-Object {
            if ($_ -match '^\s*(.+?):\s*(true|false)\s*$') {
                $currentValues[$matches[1].Trim()] = $matches[2].Trim()
            }
        }
    }

    # Build new variables section
    $newVariables = $Services | ForEach-Object {
        $service = $_
        # Explicitly set to false if service didn't exist before
        $value = if ($currentValues.ContainsKey($service)) {
            $currentValues[$service]
        }
        else {
            Write-Host "Adding new service '$service' with default value: $defaultValue"
            "$defaultValue"
        }
        
        # Calculate padding, ensuring at least 2 spaces after the longest name
        $maxLength = ($Services | Measure-Object -Property Length -Maximum).Maximum
        $padding = " " * [Math]::Max(2, ($maxLength + 2 - $service.Length))
        
        # Fixed indentation: 8 spaces before service name
        "        " + $service + ":" + $padding + $value
    }

    $serviceValuesReplacement = @"
#__MaintenanceReplacement__
$($newVariables -join "`n")
#__MaintenanceReplacement__
"@

    $updatedYaml = $serviceYamlTemplate -replace $serviceValuesPattern, $serviceValuesReplacement

    Write-Host "Writing updated YAML to file: $YamlFilePath"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline

    Add-GitChange -FilePath $YamlFilePath
}

function Update-DeprovisionMainYaml {
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Services,
        [Parameter(Mandatory = $true)]
        [string]$YamlFilePath
    )

    $serviceYamlTemplate = Get-ServiceYamlTemplate -YamlFilePath $YamlFilePath
    
    Write-Host "##[section]Updating main YAML template with all the services in folder"
    $serviceValuesPattern = '#__MaintenanceReplacement__([\s\S]*?)#__MaintenanceReplacement__'
    $serviceValuesReplacement = @"
#__MaintenanceReplacement__
- name: Services
  type: object
  default: 
$($Services | ForEach-Object { "    - name: $_" } | Join-String -Separator "`r`n")
#__MaintenanceReplacement__
"@    
    $updatedYaml = $serviceYamlTemplate -replace $serviceValuesPattern, $serviceValuesReplacement

    Write-Host "Writing updated YAML to main file: $YamlFilePath. Content:`n"
    Write-Host "$updatedYaml"
    Set-Content -Path $YamlFilePath -Value $updatedYaml -NoNewline

    Add-GitChange -FilePath $YamlFilePath
}