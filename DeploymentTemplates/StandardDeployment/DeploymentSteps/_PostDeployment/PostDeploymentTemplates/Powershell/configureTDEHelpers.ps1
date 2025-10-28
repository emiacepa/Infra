
function CheckSqlServer {
    param(
        [Parameter(Mandatory=$true)]
        [string] $replicationResourceGroupName,
        [Parameter(Mandatory=$true)]
        [string] $sqlServerReplicationName
    )

    Write-Host "Checking if $sqlServerReplicationName SQL server exists in $replicationResourceGroupName"
    $secondarySqlServer = Get-AzSqlServer -ResourceGroupName $replicationResourceGroupName -ServerName $sqlServerReplicationName -ErrorAction SilentlyContinue

    if ($null -ne $secondarySqlServer) {
        Write-Host 'Replication SQL server exists'
        return $true
    } else {
        Write-Host 'Replication SQL server does not exist'
        return $false
    }
}

function CheckKeyVault {
    param(
        [Parameter(Mandatory=$true)]
        [string] $sqlReplicationKeyvaultName
    )

    Write-Host 'Checking if secondary keyvault exist'
    $secondaryKeyVault = Get-AzKeyVault -VaultName $sqlReplicationKeyvaultName

    if ($null -ne $secondaryKeyVault) {
        Write-Host 'Replication keyvault exist'
        return $true
    } else {
        Write-Host 'Replication keyvault does not exist'
        return $false
    }
}

function AssignKeysToSqlServers {
    param(
        [Parameter(Mandatory=$true)]
        [bool] $hasSecondaryServer,
        [Parameter(Mandatory=$true)]
        [bool] $hasSecondaryKeyVault,
        [Parameter(Mandatory=$true)]
        [string] $replicationResourceGroupName,
        [Parameter(Mandatory=$true)]
        [string] $sqlServerReplicationName,
        [Parameter(Mandatory=$true)]
        [string] $resourceGroupName,
        [Parameter(Mandatory=$true)]
        [string] $sqlServerName,
        [Parameter(Mandatory=$true)]
        [object] $primaryKey,
        [Parameter(Mandatory=$true)]
        [object] $secondaryKey
    )

    if ($hasSecondaryServer) {
        # If secondary exist assign the Keys to the secondary SQL first
        Write-Host 'Attaching keys from primary and secondary keyvaults to replication SQL server'
        Add-AzSqlServerKeyVaultKey -ResourceGroupName $replicationResourceGroupName -ServerName $sqlServerReplicationName -KeyId $secondaryKey.Id
        Add-AzSqlServerKeyVaultKey -ResourceGroupName $replicationResourceGroupName -ServerName $sqlServerReplicationName -KeyId $primaryKey.Id
    }

    Write-Host 'Attaching keys from primary and secondary keyvaults to primary SQL server'
    Add-AzSqlServerKeyVaultKey -ResourceGroupName $resourceGroupName -ServerName $sqlServerName -KeyId $primaryKey.Id

    if ($hasSecondaryKeyVault) {
        Add-AzSqlServerKeyVaultKey -ResourceGroupName $resourceGroupName -ServerName $sqlServerName -KeyId $secondaryKey.Id
    }
}
