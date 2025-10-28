param storageAccounts array
param secrets array
param kvResourceGroupName string = resourceGroup().name

module storageAccount 'ts/modules:ms.storage.accounts:0.5.0' = [
  for sa in storageAccounts: {
    name: '${sa.name}-deploy'
    params: {
      name: sa.name
      allowBlobPublicAccess: sa.allowBlobPublicAccess
      allowSharedKeyAccess: sa.allowSharedKeyAccess
      supportsHttpsTrafficOnly: sa.supportsHttpsTrafficOnly
      allowCrossTenantReplication: sa.allowCrossTenantReplication
      defaultToOAuthAuthentication: sa.defaultToOAuthAuthentication
      minimumTlsVersion: sa.minimumTlsVersion
      networkAcls: sa.networkAcls
      fileServices: {}
      tableServices: {}
      blobServices: sa.blobServices
      skuName: sa.sku
      location: sa.location
    }
  }
]

module StorageAccountKey 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for sa in storageAccounts: {
    name: '${secrets[0].name}-Secret'
    scope: resourceGroup(kvResourceGroupName)
    dependsOn: [
      storageAccount[indexOf(storageAccounts, sa)]
    ]
    params: {
      keyVaultName: '${secrets[0].keyvaultName}'
      name: '${secrets[0].name}'
      value: storageAccount[indexOf(storageAccounts, sa)].outputs.StorageAccountKey
    }
  }
]
module StorageAccountAccessKey 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for sa in storageAccounts: {
    name: '${secrets[1].name}-Secret'
    scope: resourceGroup(kvResourceGroupName)
    dependsOn: [
      storageAccount[indexOf(storageAccounts, sa)]
    ]
    params: {
      keyVaultName: '${secrets[1].keyvaultName}'
      name: '${secrets[1].name}'
      value: storageAccount[indexOf(storageAccounts, sa)].outputs.connectionString
    }
  }
]

