####################################################################################################################################################################################
# Usage:
#   $list = (
#     "Parameters Must Be Referenced",
#     "DeploymentTemplate Must Not Contain Hardcoded Uri",
#     "Template Should Not Contain Blanks",
#     "IDs Should Be Derived From ResourceIDs",
#     "ResourceIds should not contain",
#     "Variables Must Be Referenced"
# )
#   .\tests\build\Test-Armttk.ps1 -Path .\templates\ -Template storageAcc.json -NestedTemplate storageAcc.nested.json -Exlusions $list
#   .\tests\build\Test-Armttk.ps1 -Path .\templates\ -Template storageAcc.json -NestedTemplate storageAcc.nested.json -Exlusions "Parameters Must Be Referenced"
# Output:
#
# Testing ARM template: .\templates\storageAcc.json
#
# The following tests are being skipped: Parameters Must Be Referenced
#
# Testing ARM template: .\templates\storageAcc.nested.json
#
# The following tests are being skipped: Parameters Must Be Referenced
#
# All tests have passed
####################################################################################################################################################################################
Param
(
    [Parameter(
        Mandatory = $true,
        HelpMessage = 'The path to the ARM templates folder'
    )]
    [ValidateNotNullOrEmpty()]
    [string]
    $Path,

    [Parameter(
        Mandatory = $true,
        HelpMessage = 'The name of the main arm template file'
    )]
    [ValidateNotNullOrEmpty()]
    [string]
    $Template,

    [Parameter(
        Mandatory = $false,
        HelpMessage = 'The name of the nested arm template file'
    )]
    [string]
    $NestedTemplate,

    [Parameter(
        Mandatory = $false,
        HelpMessage = 'The name arm-ttk tests to skip'
    )]
    [string[]]
    $Exclusions,

    [Parameter(
        Mandatory = $false,
        HelpMessage = 'Disables error throwing when used in CI'
    )]
    [switch]
    $Ci,

    [Parameter(
        Mandatory = $false,
        HelpMessage = 'Disables output of Exclusions'
    )]
    [switch]
    $HideExclusions
)

function Test-Template {
    [CmdLetBinding()]
    param (
        [Parameter(
            Mandatory = $true,
            HelpMessage = 'The name of the arm template'
        )]
        [ValidateNotNullOrEmpty()]
        [string]
        $Template,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'The name arm-ttk tests to skip'
        )]
        [string[]]
        $Skip
    )

    $errObject = @()
    $results = $null

    try {
        if ($Skip.Length -gt 0) {
            $results = Test-AzTemplate -TemplatePath $Template -Skip $Skip -ErrorAction Continue
        } else {
            $results = Test-AzTemplate -TemplatePath $Template -ErrorAction Continue
        }
    } catch {
        $msg = $_.Exception.Message
        Write-Error $msg
    }
    foreach ($test in $results) {
        if (-not $test.Passed) {
            $failure = [PSCustomObject]@{
                File  = $($test.File.Name);
                Test  = $($test.Name);
                Error = $test.Errors
            }
            $errObject += $failure
        }
    }
    return $errObject
}

Write-Information -InformationAction Continue -MessageData "Testing ARM template: $($armFile)"

# vars
$armFile = Join-Path -Path $Path -ChildPath $Template
$nestedFile = Join-Path -Path $Path -ChildPath $NestedTemplate
$testErrors = @()

# Test arm template
if (Test-Path -Path $armFile) {
    Write-Information -InformationAction Continue -MessageData "Testing ARM template: $($armFile)"
    if ($Exclusions.Length -gt 0) {
        if (!($HideExclusions)) {
            Write-Information -InformationAction Continue -MessageData "`nThe following tests are being skipped: $($Exclusions -join ', ')`n"
        }
        $output = Test-Template -Template $armFile -Skip $Exclusions
    } else {
        Write-Information -InformationAction Continue -MessageData 'All tests have been selected'
        $output = Test-Template -Template $armFile
    }
    $testErrors += $output
} else {
    Write-Error -ErrorAction Continue -Message "ARM template: $($armFile) does not exist"
}

# Test nested template
if ($NestedTemplate) {
    if (Test-Path -Path $nestedFile) {
        Write-Information -InformationAction Continue -MessageData "Testing ARM template: $($nestedFile)"
        if ($Exclusions.Length -gt 0) {
            if (!($HideExclusions)) {
                Write-Information -InformationAction Continue -MessageData "`nThe following tests are being skipped: $($Exclusions -join ', ')`n"
            }
            $output = Test-Template -Template $nestedFile -Skip $Exclusions
        } else {
            Write-Information -InformationAction Continue -MessageData 'All tests have been selected'
            $output = Test-Template -Template $nestedFile
        }
        $testErrors += $output
    } else {
        Write-Warning -WarningAction Continue -Message "ARM template: $($nestedFile) does not exist"
    }
}

# Write result
if ($testErrors.length -gt 0) {

    if (!($Ci)) {
        Write-Error -ErrorAction Continue -Message 'A template has failed arm-ttk validation tests'
        Write-Information -InformationAction Continue -MessageData 'Failure results:'
        $testErrors | Format-List -Verbose
    }
} else {
    Write-Information -InformationAction Continue -MessageData 'All tests have passed'
}

return $testErrors
