# Controller script for Services App Settings configuration
# All resource logic should be in PowerShell Library modules under PSLib folder

param (
    [string]$ResourceGroupName = $env:RESOURCEGROUPNAME,
    [string]$WebSiteStructure = $env:WEBSITESTRUCTURE,
    [string]$DefaultWorkingDirectory = $env:SYSTEM_DEFAULTWORKINGDIRECTORY,
    [string]$ArtifactAlias = $env:RELEASE_PRIMARYARTIFACTSOURCEALIAS,
    [string]$AppName = $env:APPNAME,
    [string]$AzureLocation = $env:AZURELOCATION,
    [string]$ReplicationAzureLocation = $env:REPLICATIONAZURELOCATION,
    [string]$Region = $env:REGION,
    [string]$ReplicationRegion = $env:REPLICATIONREGION,
    [string]$SettingsSourcePath = $env:SETTINGSSOURCEPATH,
    [Parameter()]
    [ValidateSet('API', 'SecondaryAPI', 'API_Bus', 'SecondaryAPI_Bus', 'API_Drools', 'SecondaryAPI_Drools', 'Bff', 'SecondaryBff', 'Functions', 'SecondaryFunctions', 'ConsumptionFunctions', 'SecondaryConsumptionFunctions', 'RulesEngine', 'SecondaryRulesEngine', 'Job', 'SecondaryJob', 'Proxy', 'SecondaryProxy', 'Thumbnail', 'SecondaryThumbnail', 'UI', 'SecondaryUI')]
    [string]$AppSettingsServiceType,
    [Parameter()]
    [switch]$DeployOnlySecondary
)

try {
    $replaceAppInsightsForSecondaryRegions = [System.Convert]::ToBoolean($AddAppSecondaryServices)
} catch [FormatException] {
    $replaceAppInsightsForSecondaryRegions = $false
}


# Import helper functions
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'Helpers\ConfigureAppSettings.ps1')

try {
    Write-Host '##[section] Configure settings'

    if (-not $AppSettingsServiceType) {
        throw "AppSettingsServiceType parameter is required"
    }

    $settingTemplatesPath = Get-AppSettingsPath -DefaultWorkingDirectory $DefaultWorkingDirectory `
        -ArtifactAlias $ArtifactAlias `
        -SettingsSourcePath $SettingsSourcePath

    # Get service configuration
    $service = Get-ServiceAppSettingsConfig -AppSettingsServiceType $AppSettingsServiceType -DeployOnlySecondary $DeployOnlySecondary
    Write-Host "Processing service configuration:"
    [PSCustomObject]$service | Format-Table -Property Name, Slot, File, SlotFile

    $locations = Get-AzLocation

    Write-Host "`nProcessing service: $($service.Name)"

    # Validate service exists in Azure
    $webApp = Get-AzWebApp -Name $service.Name -ResourceGroupName $ResourceGroupName -ErrorAction SilentlyContinue
    if (-not $webApp) {
        throw "Resource '$($service.Name)' not found in Azure."
    }

    # Process main settings
    $settingsFile = Join-Path $settingTemplatesPath "$($service.File).json"
    if (-not (Test-Path $settingsFile)) {
        throw "Settings file not found: $settingsFile"
    }

    $rawContent = Get-Content $settingsFile -Raw
    #APPSETTINGS REPLACEMENT
    if ($replaceAppInsightsForSecondaryRegions) {
        $settingsObject = Set-ApplicationInsightsSecondaryKey -SecretName 'AppInsightsInstrumentationKey' -VaultName $ENV:KeyVaultName -rawContent $rawContent
    } else {
       $settingsObject = Get-Content $settingsFile -Raw | ConvertFrom-Json
    }

    if ($settingsObject.Items.Length -eq 0) {
        throw "Empty settings in $settingsFile"
    }

    # Process slot settings if they exist
    $settingsSlotObject = $null
    if ($service.SlotFile) {
        $settingsSlotFile = Join-Path $settingTemplatesPath "$($service.SlotFile).json"
        if (Test-Path $settingsSlotFile) {
            $rawContentSlot = Get-Content $settingsSlotFile -Raw
            #APPSETTINGS REPLACEMENT
            if ($replaceAppInsightsForSecondaryRegions) {
                $settingsSlotObject = Set-ApplicationInsightsSecondaryKey -SecretName 'AppInsightsInstrumentationKey' -VaultName $ENV:KeyVaultName -rawContent $rawContentSlot
            } else {
                $settingsSlotObject = Get-Content $settingsSlotFile -Raw | ConvertFrom-Json
            }
            if ($settingsSlotObject.Items.Length -eq 0) {
                throw "Empty slot settings in $settingsSlotFile"
            }
        }
    }

    # Update region-specific settings
    if ($env:regionInUse) {
        $appLocation = ($locations | Where-Object { $_.DisplayName -eq $webApp.Location }).Location

        switch ($appLocation) {
            $AzureLocation {
                Write-Host "Updating settings for region: $AzureLocation"
                Update-RegionSetting -Settings $settingsObject -CurrentRegion $env:regionInUse -TargetRegion $Region
                if ($settingsSlotObject) {
                    Update-RegionSetting -Settings $settingsSlotObject -CurrentRegion $env:regionInUse -TargetRegion $Region
                }
            }
            $ReplicationAzureLocation {
                Write-Host "Updating settings for region: $ReplicationAzureLocation"
                Update-RegionSetting -Settings $settingsObject -CurrentRegion $env:regionInUse -TargetRegion $ReplicationRegion
                if ($settingsSlotObject) {
                    Update-RegionSetting -Settings $settingsSlotObject -CurrentRegion $env:regionInUse -TargetRegion $ReplicationRegion
                }
            }
            default {
                throw "Invalid region: $appLocation"
            }
        }
    }

    # Apply settings
    Set-GgWebAppConfiguration -ResourceGroupName $ResourceGroupName `
        -AppName $service.Name `
        -AppSettings $settingsObject.Items `
        -AppSlotSettings $settingsSlotObject.Items

    Write-Host "Successfully updated app settings for service: $($service.Name)"
}
catch {
    Write-Host "##[error]$($_.Exception.Message)"
    throw
}
