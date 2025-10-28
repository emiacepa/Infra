# Helper functions for Key Vault secrets
function Get-KeyVaultSecret {
    param (
        [string]$SecretName,
        [string]$VaultName,
        [string]$Description,
        [string]$VariableName
    )

    Write-Host
    Write-Information -InformationAction Continue -MessageData "Checking $Description..."
    $secret = Get-GgKeyVaultSecretValue -Name $SecretName -VaultName $VaultName -ErrorAction SilentlyContinue

    if ($null -eq $secret) {
        Write-Information -InformationAction Continue -MessageData "$Description is null."
        Set-Variable -Name $VariableName -Value $null -Scope Script
    } else {
        Write-Information -InformationAction Continue -MessageData "Setting $Description variable"
        $bParamStr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
        Set-Variable -Name $VariableName -Value ([System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bParamStr)) -Scope Script
    }
}

# Modified to return SecureString directly for passwords
function Get-KeyVaultPasswordSecret {
    param (
        [string]$SecretName,
        [string]$VaultName,
        [string]$Description,
        [string]$VariableName
    )

    Write-Host
    Write-Information -InformationAction Continue -MessageData "Checking $Description..."
    $secret = Get-GgKeyVaultSecretValue -Name $SecretName -VaultName $VaultName -ErrorAction SilentlyContinue

    if ($null -eq $secret) {
        Write-Information -InformationAction Continue -MessageData "$Description is null."
        Set-Variable -Name $VariableName -Value $null -Scope Script
    } else {
        # For passwords, we keep them as SecureString
        Set-Variable -Name $VariableName -Value $secret -Scope Script
    }
}

function Get-RbtKeyVaultSecret {
    param (
        [string]$SecretName,
        [string]$VaultName,
        [string]$AppName,
        [bool]$EnableWebJob
    )

    Write-Host
    Write-Information -InformationAction Continue -MessageData 'Checking RBT app username...'
    $rbtLoginUsername = Get-GgKeyVaultSecretValue -Name $SecretName -VaultName $VaultName -ErrorAction SilentlyContinue

    if (($null -eq $rbtLoginUsername) -and $EnableWebJob) {
        Write-Information -InformationAction Continue -MessageData "RBT app username is null. A new one will be created and stored in KeyVault: $VaultName"
        $rbtLoginUsername = ConvertTo-SecureString ('{0}robot' -f $AppName) -AsPlainText -Force
        Set-GgKeyVaultSecretValue -VaultName $VaultName -Name $SecretName -SecretValue $rbtLoginUsername -Overwrite Different

        Write-Information -InformationAction Continue -MessageData 'Setting RBT app username variable'
        $bParamStr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($rbtLoginUsername)
        $script:rbtSqlLogin = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bParamStr)
    } elseif ($null -eq $rbtLoginUsername) {
        Write-Information -InformationAction Continue -MessageData 'RBT app username is null.'
        $script:rbtSqlLogin = $null
    } else {
        Write-Information -InformationAction Continue -MessageData 'Setting RBT app username variable'
        $bParamStr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($rbtLoginUsername)
        $script:rbtSqlLogin = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bParamStr)
    }
}

# Function to convert connection string to database list
function ConvertTo-DbList {
    [CmdletBinding()]
    param (
        # List of Json Connection strings
        [Parameter(Mandatory)]
        [array]
        $ConnectionStringJsons
    )

    $databaseList = @()

    foreach ($ConnectionStringJson in $ConnectionStringJsons) {
        Write-Information -InformationAction Continue -MessageData "`nProcessing connection string JSON: $ConnectionStringJson"
        $connStrings = ConvertFrom-Json $ConnectionStringJson

        foreach ($item in $connStrings) {
            if ($item.connectionString -notmatch 'Microsoft.KeyVault') {
                Write-Information -InformationAction Continue -MessageData "`nProcessing connection string: $($item.connectionString)"

                if ($item.connectionString -match 'Server=([^;]+);.*Initial Catalog=([^;]+)') {
                    $databaseServerName = $matches[1]
                    $databaseName = $matches[2]

                    # Clean up server name if it contains 'tcp:'
                    if ($databaseServerName -match 'tcp:(.+)') {
                        $databaseServerName = $matches[1]
                    }

                    # Remove port if present
                    if ($databaseServerName -match '([^,]+),\d+') {
                        $databaseServerName = $matches[1]
                    }

                    # Handle secondary servers
                    $databaseServerName = if ($databaseServerName -like '*secondary.database*') {
                        $databaseServerName.Replace('.secondary.', '.')
                    } else {
                        $databaseServerName
                    }

                    if (-not ($databaseList | Where-Object { $_.dbName -eq $databaseName -and $_.dbServerName -eq $databaseServerName })) {
                        $dbObject = [PSCustomObject]@{
                            'dbName'       = $databaseName
                            'dbServerName' = $databaseServerName
                        }

                        $databaseList += $dbObject
                        Write-Information -InformationAction Continue -MessageData "Added database to list: $databaseName on server $databaseServerName"
                    } else {
                        Write-Information -InformationAction Continue -MessageData "Database $databaseName on server $databaseServerName already exists in the list"
                    }
                } else {
                    Write-Warning "Could not parse Server and Initial Catalog from connection string: $($item.connectionString)"
                }
            } else {
                Write-Warning "Connection string contains KeyVault reference: $($item.connectionString)"
            }
        }
    }

    Write-Information -InformationAction Continue -MessageData "`nReturn Database List"
    Write-Information -InformationAction Continue -MessageData 'Database List from ConvertTo-DbList:'
    $databaseList | ForEach-Object {
        Write-Information -InformationAction Continue -MessageData "Server: $($_.dbServerName), Database: $($_.dbName)"
    }

    return $databaseList
}

function Add-ServiceConnectionString {
    param (
        [string]$ServiceFlag,
        [string]$ConnectionStringVar
    )

    switch ($ServiceFlag) {
        'ADDAPPSERVICEAPI' {
            if ($env:ADDAPPSERVICEAPI -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDAPPSERVICEAPI = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:APICONNECTIONSTRINGS)`n"
                return $env:APICONNECTIONSTRINGS
            }
        }
        'ADDBFFSERVICE' {
            if ($env:ADDBFFSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDBFFSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:BFFCONNECTIONSTRINGS)`n"
                return $env:BFFCONNECTIONSTRINGS
            }
        }
        'ADDFILEUPLOADSERVICE' {
            if ($env:ADDFILEUPLOADSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDFILEUPLOADSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:FILEUPLOADCONNECTIONSTRINGS)`n"
                return $env:FILEUPLOADCONNECTIONSTRINGS
            }
        }
        'ADDCOMMSSERVICE' {
            if ($env:ADDCOMMSSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDCOMMSSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:FUNCTIONCONNECTIONSTRINGS)`n"
                return $env:FUNCTIONCONNECTIONSTRINGS
            }
        }
        'ADDAPPSERVICEWEBJOB' {
            if ($env:ADDAPPSERVICEWEBJOB -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDAPPSERVICEWEBJOB = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:JOBSCONNECTIONSTRINGS)`n"
                return $env:JOBSCONNECTIONSTRINGS
            }
        }
        'ADDTHUMBNAILSERVICE' {
            if ($env:ADDTHUMBNAILSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDTHUMBNAILSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:THUMBNAILCONNECTIONSTRINGS)`n"
                return $env:THUMBNAILCONNECTIONSTRINGS
            }
        }
        'ADDAPPFUNCTIONSERVICE' {
            if ($env:ADDAPPFUNCTIONSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDAPPFUNCTIONSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:FUNCTIONCONNECTIONSTRINGS)`n"
                return $env:FUNCTIONCONNECTIONSTRINGS
            }
        }
        'ADDREPORTINGSERVICE' {
            if ($env:ADDREPORTINGSERVICE -eq 'true') {
                Write-Information -InformationAction Continue -MessageData 'ADDREPORTINGSERVICE = true: Retrieving Connection Strings from variables'
                Write-Host "$($env:REPORTINGCONNECTIONSTRINGS)`n"
                return $env:REPORTINGCONNECTIONSTRINGS
            }
        }
    }
    return $null
}

function Set-SqlDbUser {
    [CmdletBinding()]
    param (
        # List of DB names
        [Parameter(Mandatory)]
        [array]
        $DatabaseList,

        # Parameter help description
        [Parameter(Mandatory)]
        [string]
        $DatabaseServer,

        # Parameter help description
        [Parameter(Mandatory)]
        [string]
        $DatabaseRg,

        [Parameter(Mandatory)]
        [string]
        $SqlAdmLogin,

        [Parameter(Mandatory)]
        [securestring]
        $SqlAdminPw,

        [Parameter(Mandatory)]
        [string]
        $SqlLogin,

        [Parameter(Mandatory)]
        [securestring]
        $SqlLoginPw,

        [Parameter()]
        [string]
        $RbtLogin

    )

    Update-AzConfig -DisplayBreakingChangeWarning $false | Out-Null

    foreach ($database in $DatabaseList) {

        Write-Output "`nConfiguring DB Login and role on $($database.dbName)/$($database.dbServerName)"

        Set-GgSqlLoginPassword -DataSource $database.dbServerName -Database $database.dbName -AdminId $SqlAdmLogin -AdminPassword $SqlAdminPw -LoginId $SqlLogin -LoginPassword $SqlLoginPw

        if ($null -ne $RbtLogin -and $RbtLogin -ne '') {
            Set-GgSqlLoginPassword -DataSource $database.dbServerName -Database $database.dbName -AdminId $SqlAdmLogin -AdminPassword $SqlAdminPw -LoginId $RbtLogin -LoginPassword $SqlLoginPw
        }

        Write-Output "DB Login and role configured on $($database.dbName)/$($database.dbServerName)"

    }
    Update-AzConfig -DisplayBreakingChangeWarning $true | Out-Null

}

function Get-SubnetAddress {
    param (
        [IPAddress]$IP,
        [ValidateRange(0, 32)][int]$maskbits
    )

    # Convert the mask to type [IPAddress]:
    $mask = ([Math]::Pow(2, $MaskBits) - 1) * [Math]::Pow(2, (32 - $MaskBits))
    $maskbytes = [BitConverter]::GetBytes([UInt32] $mask)
    $DottedMask = [IPAddress]((3..0 | ForEach-Object { [String] $maskbytes[$_] }) -join '.')

    # bitwise AND them together, and you've got the subnet ID
    $lower = [IPAddress] ( $ip.Address -band $DottedMask.Address )

    # We can do a similar operation for the broadcast address
    # subnet mask bytes need to be inverted and reversed before adding
    $LowerBytes = [BitConverter]::GetBytes([UInt32] $lower.Address)
    [IPAddress]$upper = (0..3 | ForEach-Object { $LowerBytes[$_] + ($maskbytes[(3 - $_)] -bxor 255) }) -join '.'

    # Make an object with first and last ip
    return [pscustomobject][ordered]@{
        Lower = $lower
        Upper = $upper
    }
}

function Get-SubnetFirewallRulesObject {
    param (
        [string]$sqlDatabaseFirewallRules
    )
    $ipRanges = ConvertFrom-Json $sqlDatabaseFirewallRules
    $subnetAddressesList = @()
    #iterate to create an object that contains lower and upper ip address
    foreach ($ipRange in $ipRanges) {
        $ip = $ipRange.Split('/')[0]
        $subnet = $ipRange.Split('/')[1]
        $subnetAddresses = Get-SubnetAddress $ip $subnet
        $subnetAddressesList += $subnetAddresses
    }
    return $subnetAddressesList
}

function Set-SqlFirewallRule {
    [CmdletBinding()]
    param (
        # Reference Name
        [Parameter(Mandatory)]
        [string]
        $ReferenceName,

        # List of DB names
        [Parameter(Mandatory)]
        [array]
        $DatabaseList,

        # Service Principal ipAddresses to add
        [Parameter()]
        [array]
        $ServicePrincipals = @(),

        #Additional firewall rules
        [Parameter()]
        [string] $sqlDatabaseFirewallRules,

        #Additional firewall rules
        [Parameter()]
        [string] $sqlDatabaseMiscFirewallRules,

        # Parameter help description
        [Parameter(Mandatory)]
        [string]
        $databaseServer,

        # Parameter help description
        [Parameter(Mandatory)]
        [string]
        $databaseRg,

        [Parameter(Mandatory)]
        [string]
        $SqlAdmLogin,

        [Parameter(Mandatory)]
        [securestring]
        $SqlAdminPw,

        [parameter()]
        [bool]
        $ClearAll = $true
    )

    #SQL Database level firewall rules
    Update-AzConfig -DisplayBreakingChangeWarning $false | Out-Null
    if (0 -ne $ServicePrincipals.Length) {
        foreach ($db in $DatabaseList) {
            Write-Information -InformationAction Continue -MessageData "Setting DB level firewall rules on $($db.dbName)"

            #if (Get-AzSqlDatabase -DatabaseName $db -ServerName (($databaseServer).replace('.database.windows.net', '')) -ResourceGroupName $databaseRg -ErrorAction SilentlyContinue) {
            Write-Information -InformationAction Continue -MessageData "Setting DB level firewall rules on $($db.name) using IP Ranges"
            $subnetFirewallRulesObject = Get-SubnetFirewallRulesObject -sqlDatabaseFirewallRules $sqlDatabaseFirewallRules
            Set-GgSqlFirewallIpRangesRuleDatabaseLevel -ReferenceName $ReferenceName -SqlServer $db.dbServerName -Database $db.dbName -AdminId $SqlAdmLogin -AdminPassword $sqlAdminPw -IPAddresses $subnetFirewallRulesObject -ClearAll $ClearAll

            if ($sqlDatabaseMiscFirewallRules.Length -gt 0) {
                Write-Information -InformationAction Continue -MessageData "Setting misc DB level firewall rules on $($db.dbName)"
                $addFirewallRules = ConvertFrom-Json $sqlDatabaseMiscFirewallRules
                Set-GgSqlFirewallRuleDatabaseLevel -ReferenceName 'miscRules' -SqlServer $db.dbServerName -Database $db.dbName -AdminId $SqlAdmLogin -AdminPassword $sqlAdminPw -IPAddresses $addFirewallRules
            }

            Write-Output "Firewall rules set on $db"
            #}
        }
    } else {
        Write-Host '##[warning] No service principals found.'
    }

    Update-AzConfig -DisplayBreakingChangeWarning $true | Out-Null
}
