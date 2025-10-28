# Helper functions for App Settings configuration

function Get-ServiceAppSettingsConfig {
    param (
        [Parameter(Mandatory)]
        [string]$AppSettingsServiceType,
        [bool]$DeployOnlySecondary = $false
    )

    $sharedFunctionsConfig = @{
        Name = $env:FRAMEWORKFUNCTIONSNAME
        File = $env:FUNCTIONAPPSETTINGFILE
    }

    $sharedSecondaryFunctionsConfig = @{
        Name = $env:FRAMEWORKFUNCTIONSNAMESECONDARY
        File = $env:SECONDARYFUNCTIONAPPSETTINGFILE
    }

    $serviceConfigs = @{
        'Functions' = $sharedFunctionsConfig
        'ConsumptionFunctions' = $sharedFunctionsConfig
        'RulesEngine' = $sharedFunctionsConfig
        'SecondaryFunctions' = $sharedSecondaryFunctionsConfig
        'SecondaryConsumptionFunctions' = $sharedSecondaryFunctionsConfig
        'SecondaryRulesEngine' = $sharedSecondaryFunctionsConfig
        'API' = @{
            Name     = $env:APINAME
            File     = $env:APIAPPSETTINGFILE
            Slot     = "$($env:APINAME)-staging"
            SlotFile = $env:APISLOTAPPSETTINGFILE
        }
        'SecondaryAPI' = @{
            Name     = $env:SECONDARYAPPNAME
            File     = $env:SECONDARYAPIAPPSETTINGFILE
            Slot     = "$($env:SECONDARYAPPNAME)-staging"
            SlotFile = $env:SECONDARYAPISLOTAPPSETTINGFILE
        }
        'API_Bus' = @{
            Name     = $env:APINAME
            File     = $env:APIAPPSETTINGFILE
            Slot     = "$($env:APINAME)-staging"
            SlotFile = $env:APISLOTAPPSETTINGFILE
        }
        'SecondaryAPI_Bus' = @{
            Name     = $env:SECONDARYAPPNAME
            File     = $env:SECONDARYAPIAPPSETTINGFILE
            Slot     = "$($env:SECONDARYAPPNAME)-staging"
            SlotFile = $env:SECONDARYAPISLOTAPPSETTINGFILE
        }
        'API_Drools' = @{
            Name     = $env:APINAME
            File     = $env:APIAPPSETTINGFILE
            Slot     = "$($env:APINAME)-staging"
            SlotFile = $env:APISLOTAPPSETTINGFILE
        }
        'SecondaryAPI_Drools' = @{
            Name     = $env:SECONDARYAPPNAME
            File     = $env:SECONDARYAPIAPPSETTINGFILE
            Slot     = "$($env:SECONDARYAPPNAME)-staging"
            SlotFile = $env:SECONDARYAPISLOTAPPSETTINGFILE
        }
        'Bff' = @{
            Name = $env:BFFNAME
            File = $env:BFFAPPSETTINGFILE
        }
        'SecondaryBff' = @{
            Name = $env:SECONDARYBFFNAME
            File = $env:SECONDARYBFFAPPSETTINGFILE
        }
        'Job' = @{
            Name = $env:JOBSNAME
            File = $env:JOBSAPPSETTINGFILE
        }
        'SecondaryJob' = @{
            Name = $env:SECONDARYJOBSNAME
            File = $env:SECONDARYJOBSAPPSETTINGFILE
        }
        'Proxy' = @{
            Name = $env:PROXYNAME
            File = $env:PROXYAPPSETTINGFILE
        }
        'SecondaryProxy' = @{
            Name = $env:SECONDARYPROXYNAME
            File = $env:SECONDARYPROXYAPPSETTINGFILE
        }
        'Thumbnail' = @{
            Name = $env:THUMBNAILNAME
            File = $env:THUMBNAILAPPSETTINGFILE
        }
        'SecondaryThumbnail' = @{
            Name = $env:SECONDARYTHUMBNAILNAME
            File = $env:SECONDARYTHUMBNAILAPPSETTINGFILE
        }
        'UI' = @{
            Name = $env:UINAME
            File = $env:UIAPPSETTINGFILE
        }
        'SecondaryUI' = @{
            Name = $env:SECONDARYUINAME
            File = $env:SECONDARYUIAPPSETTINGFILE
        }
    }

    if ($DeployOnlySecondary -and -not $AppSettingsServiceType.StartsWith('Secondary')) {
        throw "When DeployOnlySecondary is true, only secondary services can be deployed. Invalid service: $AppSettingsServiceType"
    }

    $serviceConfig = $serviceConfigs[$AppSettingsServiceType]
    if (-not $serviceConfig) {
        throw "Invalid service type: $AppSettingsServiceType"
    }

    return $serviceConfig
 }

function Update-RegionSetting {
    param (
        [Parameter(Mandatory)]
        [object]$Settings,
        [string]$CurrentRegion,
        [string]$TargetRegion
    )

    foreach ($setting in $Settings.Items) {
        $setting.value = $setting.value -Replace $CurrentRegion, $TargetRegion
    }
}

function Get-AppSettingsPath {
    param (
        [Parameter(Mandatory)]
        [string]$DefaultWorkingDirectory,
        [string]$ArtifactAlias,
        [string]$SettingsSourcePath
    )

    $settingTemplatesPath = $SettingsSourcePath
    if ([string]::IsNullOrEmpty($settingTemplatesPath)) {
        $settingTemplatesPath = Join-Path $DefaultWorkingDirectory $ArtifactAlias "SettingTemplates"
    }

    if (-not (Test-Path -Path $settingTemplatesPath)) {
        throw "Settings path not found: $settingTemplatesPath"
    }

    return $settingTemplatesPath
}

function Set-ApplicationInsightsSecondaryKey {
    param(
        [Parameter(Mandatory=$true)]
        [string]$SecretName,
        [Parameter(Mandatory=$true)]
        [string]$VaultName,
        [Parameter(Mandatory=$true)]
        [string]$rawContent
    )

    Write-Host "##[section]Performing Application Insights key replacement..."

    # Get the key from vault
    $appInsightsKey = Get-AzKeyVaultSecret -Name $SecretName -VaultName $VaultName -AsPlainText

    if (-not [string]::IsNullOrWhiteSpace($appInsightsKey)) {
        # Check if original key exists in content
        if ($rawContent.Contains($appInsightsKey)) {
            $updatedContent = $rawContent.Replace($appInsightsKey, $ENV:AppInsightsSecondaryKey)
            Write-Host "Application Insights instrumentation key replacement completed"

            # Simple verification
            if (-not $updatedContent.Contains($ENV:AppInsightsSecondaryKey)) {
                Write-Warning "Verification failed: New Application Insights instrumentation key not found in content!"
            }
        } else {
            Write-Warning "Original key not found in content"
            $updatedContent = $rawContent
        }
    } else {
        Write-Host "Could not retrieve Application Insights key from Key Vault - no replacement performed"
        $updatedContent = $rawContent
    }

    return $updatedContent | ConvertFrom-Json
}
