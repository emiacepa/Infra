[CmdletBinding()]
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingInvokeExpression', '')]
param (
    [Parameter()]
    [switch]
    $CI
)

# Write-Information -InformationAction Continue -MessageData '[Task]:: Update bicep'
# az bicep upgrade

Write-Information -InformationAction Continue -MessageData "[Debug]:: Value of env sdwpath $($env:sdwPath)"

Write-Information -InformationAction Continue -MessageData '[Task]:: Checking PSScriptAnalyzer module'
if (!(Get-Module PSScriptAnalyzer -ListAvailable)) {
    Write-Information -InformationAction Continue -MessageData '[Task]:: PSScriptAnalyzer not found, installing from PowerShell Gallery'
    Install-Module -Name PSScriptAnalyzer -Force -Scope CurrentUser -SkipPublisherCheck
    Write-Information -InformationAction Continue -MessageData '[Task]:: PSScriptAnalyzer module installed successfully'
} # if (!(Get-Module PSScriptAnalyzer -ListAvailable)) {
else {
    Write-Information -InformationAction Continue -MessageData '[Task]:: PSScriptAnalyzer module found'
}

Write-Information -InformationAction Continue -MessageData '[Task]:: Checking ARM-TTK module'
if (!(Get-Command Test-AzTemplate -ErrorAction SilentlyContinue)) {
    Write-Information -InformationAction Continue -MessageData '[Task]:: ARM-TTK not found, downloading and installing'

    $armTtkPath = Join-Path $env:TEMP 'arm-ttk'
    $armTtkZip = Join-Path $env:TEMP 'arm-ttk.zip'

    try {
        # Download ARM-TTK from GitHub
        Write-Information -InformationAction Continue -MessageData '[Task]:: Downloading ARM-TTK from GitHub'
        $armTtkUrl = 'https://github.com/Azure/arm-ttk/releases/latest/download/arm-ttk.zip'
        Invoke-WebRequest -Uri $armTtkUrl -OutFile $armTtkZip -UseBasicParsing

        # Extract the zip file
        Write-Information -InformationAction Continue -MessageData '[Task]:: Extracting ARM-TTK'
        if (Test-Path $armTtkPath) {
            Remove-Item -Path $armTtkPath -Recurse -Force
        }
        Expand-Archive -Path $armTtkZip -DestinationPath $armTtkPath -Force

        # Find the module manifest file
        Write-Information -InformationAction Continue -MessageData '[Task]:: Locating ARM-TTK module manifest'
        $moduleManifest = Get-ChildItem -Path $armTtkPath -Filter 'arm-ttk.psd1' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

        if ($moduleManifest) {
            # Import the module
            Write-Information -InformationAction Continue -MessageData "[Task]:: Importing ARM-TTK module from $($moduleManifest.FullName)"
            Import-Module $moduleManifest.FullName -Force

            Write-Information -InformationAction Continue -MessageData '[Task]:: ARM-TTK installed and imported successfully'
        } else {
            Write-Error 'ARM-TTK module manifest (arm-ttk.psd1) not found in extracted files'
        }

        # Clean up zip file
        Remove-Item -Path $armTtkZip -Force
    } catch {
        Write-Error "Failed to install ARM-TTK: $_"
        Write-Error 'Please install ARM-TTK manually from https://github.com/Azure/arm-ttk'
    }
} else {
    Write-Information -InformationAction Continue -MessageData '[Task]:: ARM-TTK module found'
    # Import if not already imported
    if (!(Get-Module arm-ttk)) {
        Import-Module arm-ttk -ErrorAction SilentlyContinue
    }
}

if (!($CI)) {
    Write-Information -InformationAction Continue -MessageData '[Task]:: Starting Pester, Script Analyzer and ARM TTK tests'
} else {
    Write-Information -InformationAction Continue -MessageData '[Task]:: Starting Pester and Script Analyzer Tests'
}
$status = 0

# module import is needed to use the type [PesterConfiguration]  https://github.com/pester/Pester/issues/1674
Write-Information -InformationAction Continue -MessageData '[Task]:: Checking Pester module'
$pesterModules = Get-Module -Name pester -ListAvailable
if ($pesterModules) {
    if (!($pesterModules.version.Major -gt 3)) {
        Write-Error '[Task]:: Pester version 3.40 needs to be removed from the system'
    }
    if ($pesterModules.version.Major -lt 5) {
        Write-Warning '[Task]:: Please install Pester 5.x or above'
    } else {
        Write-Information -InformationAction Continue -MessageData '[Task]:: Pester version 5 or above installed'
    }
} else {
    Write-Error '[Task]:: Pester Not Installed'
}

Write-Information -InformationAction Continue -MessageData '[Task]:: Running PowerShell parse tests'

$psFiles = Get-ChildItem -Path $pwd -Recurse -Include *.ps1 -File

$psParseErrors = @()

foreach ($psFile in $psFiles) {
    Write-Information -InformationAction Continue -MessageData "Checking: $psFile for encoding errors"
    if (Test-Path $psFile -ErrorAction SilentlyContinue) {
        $psFileContent = Get-Content -Path $psFile -ErrorAction Stop
        $parseError = $null
        $null = [System.Management.Automation.PSParser]::Tokenize($psFileContent, [ref]$parseError)
        $parseError

        $parseObject = New-Object PSObject -Property @{
            filename     = $psFile.Name
            filepath     = $psFile.FullName
            errorMessage = $parseError.Message
        }
        if ($parseError) {
            Write-Information -InformationAction Continue -MessageData "Adding endcoding error for: $psFile to output"
            $psParseErrors += $parseObject
        }

    } else {
        Write-Warning "File not found: $psFile"
    }
}# foreach ($psFile in $psFiles) {


foreach ($psParseError in $psParseErrors) {

    Write-Information -InformationAction Continue -MessageData "[Failure]::$($psParseError.Test) : $($psParseError.Error)`n`n"
    $filename = (New-Guid).Guid

    # Set output path - use sdwPath if available, otherwise use current directory
    $xmlOutputPath = if ($env:sdwPath) { "$($env:sdwPath)/JUnitResults" } else { Join-Path $pwd 'TestResults' }

    Write-Information -InformationAction Continue -MessageData '[Task]:: Create junit test file from PowerShell parse output'
    New-Item -ItemType Directory -Path $xmlOutputPath -Force | Out-Null
    $parseXmlFile = "$xmlOutputPath/TEST-ParseError-$filename.xml"

    New-JunitCustomXMLOutput -ResultFilePath $parseXmlFile `
        -className $($psParseError.FileName) -result 'Error' `
        -InnerTestText $($psParseError.errorMessage) -failureText "Failed on rule: $($psParseError.errorMessage) : $($psParseError.filepath)"

    Write-Output "XML file created for parse error: $parseXmlFile"

    $psParseErrors | Format-Table
    $status += 4

} # foreach ($psParseErrors in $psParseErrors)


Import-Module -Name 'Pester' -Force
Write-Information -InformationAction Continue -MessageData '[Task]:: Running Pester tests'

if (Get-ChildItem -Filter 'build.tests.ps1' -Recurse) {

    # Define test result output paths
    $pesterResultsPath = Join-Path $pwd 'commitValidate.Results.XML'
    $pesterCoveragePath = Join-Path $pwd 'commitValidate.Coverage.xml'

    if ($Env:Build_BuildId) {
        $configuration = [PesterConfiguration]@{
            Run          = @{
                Path          = './'
                TestExtension = '.build.tests.ps1'
                Exit          = $false
                PassThru      = $true
            }
            Should       = @{
                ErrorAction = 'SilentlyContinue'
            }
            CodeCoverage = @{
                Enabled    = $true
                OutputPath = $pesterCoveragePath
            }
            Output       = @{
                Verbosity = 'Normal'
            }
            TestResult   = @{
                Enabled      = $true
                OutputPath   = $pesterResultsPath
                OutputFormat = 'NUnitXml'
            }
        }
    } # End of if($build.id){
    else {
        $configuration = [PesterConfiguration]@{
            Run          = @{
                Path          = './'
                TestExtension = '.build.tests.ps1'
                Exit          = $false
                PassThru      = $true
            }
            Should       = @{
                ErrorAction = 'SilentlyContinue'
            }
            CodeCoverage = @{
                Enabled    = $true
                OutputPath = $pesterCoveragePath
            }
            Output       = @{
                Verbosity = 'Normal'
            }
            TestResult   = @{
                Enabled      = $true
                OutputPath   = $pesterResultsPath
                OutputFormat = 'NUnitXml'
            }
        }
    } # End of Else


    $null = $result
    $result = Invoke-Pester -Configuration $configuration

    # Output the test results file path
    if (Test-Path $pesterResultsPath) {
        Write-Output "XML file created for Pester results: $pesterResultsPath"
        Write-Host "##vso[task.uploadfile]$pesterResultsPath"
    } else {
        Write-Warning "Pester results XML file was NOT created at: $pesterResultsPath"
    }

    # Output the code coverage file path if it exists
    if ($configuration.CodeCoverage.Enabled -and (Test-Path $pesterCoveragePath)) {
        Write-Output "XML file created for Pester coverage: $pesterCoveragePath"
    }

    if ($result.FailedCount -ne 0) {
        Write-Information -InformationAction Continue -MessageData "[Error]:: `n"
        $result.Failed.ErrorRecord
        $status += 1
    } else {
        Write-Information -InformationAction Continue -MessageData "[Task]:: Pester Tests passed`n"
    }

}# if(Get-ChildItem -Filter "build.tests.ps1" -Recurse){

else {
    Write-Warning "Skipping: No Pester test files found with the extension 'build.tests.ps1'"
}

Write-Information -InformationAction Continue -MessageData "[Task]:: ScriptAnalyzer`n"

$null = $results

$results = Invoke-ScriptAnalyzer -Path '.\' -Recurse -Settings '.vscode\psCodeStandards\CodeStandards.psd1' -SaveDscDependency -ErrorAction SilentlyContinue

foreach ($result in $results) {
    if ($result.Message.length -ne 0) {
        Write-Information -InformationAction Continue -MessageData "[Failure]::$($result.RuleName) : $($result.Message)`n`n"

        $filename = (New-Guid).Guid

        # Set output path - use sdwPath if available, otherwise use current directory
        $xmlOutputPath = if ($env:sdwPath) { "$($env:sdwPath)/JUnitResults" } else { Join-Path $pwd 'TestResults' }

        Write-Information -InformationAction Continue -MessageData '[Task]:: Create junit test file from script analyzer output'
        New-Item -ItemType Directory -Path $xmlOutputPath -Force | Out-Null
        $analyzerXmlFile = "$xmlOutputPath/TEST-Analyzer-$filename.xml"

        New-JunitCustomXMLOutput -ResultFilePath $analyzerXmlFile `
            -className $($result.scriptName) -result $($result.Severity) `
            -InnerTestText $($result.Message) -failureText "Failed on rule: $($result.RuleName) : $($result.ScriptPath)"

        Write-Output "XML file created for Script Analyzer: $analyzerXmlFile"

        $result | Format-Table
        $status += 2
    }
}

if ($result.Message.length -eq 0) {
    Write-Information -InformationAction Continue -MessageData "[Task]:: ScriptAnalyzer Tests passed`n"
}


$bicepFiles = Get-ChildItem -Filter '*.bicep' -Recurse -Depth 100

Write-Information -InformationAction Continue -MessageData '[Task]:: Building Bicep files for  ARM-TTK'

# foreach ($file in $bicepFiles) {
#     $output = 'az bicep build -f ' + $file.FullName
#     Write-Host $output
#     Invoke-Expression $output
# }

$bicepFiles | ForEach-Object -Parallel {
    # Build bicep files with warnings suppressed for use-recent-api-versions and bicep upgrade warnings
    $buildOutput = & az bicep build --file $_.FullName 2>&1

    # Filter out use-recent-api-versions warnings and bicep upgrade warnings but show other output
    $filteredOutput = $buildOutput | Where-Object {
        $_ -notmatch 'use-recent-api-versions' -and
        $_ -notmatch 'A new Bicep release is available' -and
        $_ -notmatch 'Upgrade now by running' -and
        $_ -notmatch 'az bicep upgrade'
    }

    if ($filteredOutput) {
        Write-Host $filteredOutput
    }
} #-ThrottleLimit 4  # Adjust the throttle limit as needed


Write-Information -InformationAction Continue -MessageData '[Task]:: Running ARM-TTK'

#$armTemplates = Get-ChildItem -Path '.\ResourceTemplates' -Recurse -Include '*template.json', 'resources.json'
$armTemplates = Get-ChildItem -Path '.\ResourceTemplates' -Recurse -Include '*.json' -Exclude '*parameters.json'

$list = (
    'Parameters Must Be Referenced',
    'use parent property',
    'DeploymentTemplate Must Not Contain Hardcoded Uri',
    'Template Should Not Contain Blanks',
    'IDs Should Be Derived From ResourceIDs',
    'ResourceIds should not contain',
    'apiVersions Should Be Recent',
    'DependsOn Best Practices',
    'providers apiVersions Is Not Permitted',
    'Location Should Not Be Hardcoded',
    'DeploymentParameters Should Have Value',
    'Secure Params In Nested Deployments',
    'VM Size Should Be A Parameter',
    'Password params must be secure',
    'URIs Should Be Properly Constructed'
)

$armTTKResults = @()

if ($armTemplates) {

    # Get the ARM-TTK module path to pass to parallel threads
    $armTtkModule = Get-Module arm-ttk
    $armTtkModulePath = if ($armTtkModule) { $armTtkModule.Path } else { $null }

    $armTTKResults = $armTemplates | ForEach-Object -Parallel {

        # Import ARM-TTK module in this parallel thread
        if ($using:armTtkModulePath) {
            Import-Module $using:armTtkModulePath -ErrorAction SilentlyContinue
        } elseif (Get-Command Test-AzTemplate -ErrorAction SilentlyContinue) {
            # Module might be globally available
        } else {
            # Try to find and import ARM-TTK
            $moduleManifest = Get-ChildItem -Path "$env:TEMP\arm-ttk" -Filter 'arm-ttk.psd1' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($moduleManifest) {
                Import-Module $moduleManifest.FullName -ErrorAction SilentlyContinue
            }
        }

        .\.vscode\scripts\Test-Armttk.ps1 -Path $_.DirectoryName -Template $_.name -Exclusions $using:list -Ci #-HideExclusions

    }# $armTemplates | ForEach-Object -Parallel {

    if ($armTTKResults.error.count -gt 0) {
        Write-Information -InformationAction Continue -MessageData "[ERROR]:: ARM-TTK Tests failed`n"
        foreach ($armTTKResult in $armTTKResults) {

            Write-Information -InformationAction Continue -MessageData "[Failure]::$($armTTKResult.Test) : $($armTTKResult.Error)`n`n"
            $filename = (New-Guid).Guid

            # Set output path - use sdwPath if available, otherwise use current directory
            $xmlOutputPath = if ($env:sdwPath) { "$($env:sdwPath)/JUnitResults" } else { Join-Path $pwd 'TestResults' }

            Write-Information -InformationAction Continue -MessageData '[Task]:: Create junit test file from ARM-TTK output'
            New-Item -ItemType Directory -Path $xmlOutputPath -Force | Out-Null
            $armTtkXmlFile = "$xmlOutputPath/TEST-ARMTTK-$filename.xml"

            New-JunitCustomXMLOutput -ResultFilePath $armTtkXmlFile `
                -className $($armTTKResult.File) -result 'Error' `
                -InnerTestText $($armTTKResult.Error) -failureText "Failed on rule: $($armTTKResult.Test) : $($armTTKResult.File)"

            Write-Output "XML file created for ARM-TTK: $armTtkXmlFile"

            $armTTKResult | Format-Table
            $status += 2

        } # foreach ($armTTKResult in $armTTKResults)

        $status += 3
    } # End of if ($armTTKResult.error.count -ne 0) {
    else {
        Write-Information -InformationAction Continue -MessageData "[Task]:: ARM-TTK Tests passed`n"
    }


} # if ($armTemplates) {
else {
    Write-Warning 'No ARM Templates found'
}



if ($status -eq 0) {
    Write-Information -InformationAction Continue -MessageData '[Task]:: All tests have passed'
} elseif ($status -eq 1) {
    Write-Warning '[Task]:: Pester tests have failed'
} elseif ($status -eq 2) {
    Write-Warning '[Task]:: Analyzer tests have failed'
} elseif ($status -eq 3) {
    Write-Error '[Task]:: Arm TTK tests have failed'
} else {
    Write-Error '[Task]:: Multiple tests have failed'
}
