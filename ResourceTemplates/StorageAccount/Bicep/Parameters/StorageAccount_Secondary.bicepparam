using './../StorageAccount.bicep'

param kvResourceGroupName = readEnvironmentVariable('SECONDARYRESOURCEGROUPNAME', '__null__')

param storageAccounts = [
  {
    name: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')
    kind: readEnvironmentVariable('azureStorageKind', '__null__')
    sku: readEnvironmentVariable('azureStorageType', '__null__')
    location: readEnvironmentVariable('replicationAzureLocation', '__null__')
    resourcegroupname: readEnvironmentVariable('SECONDARYRESOURCEGROUPNAME', '__null__')
    allowBlobPublicAccess: bool(readEnvironmentVariable('azureStorageAllowBlobPublicAccess', 'false'))
    allowSharedKeyAccess: bool(readEnvironmentVariable('azureStorageAllowSharedKeyAccess', 'false'))
    supportsHttpsTrafficOnly: bool(readEnvironmentVariable('azureStorageSupportsHttpsTrafficOnly', 'true'))
    allowCrossTenantReplication: bool(readEnvironmentVariable('azureStorageAllowCrossTenantReplication', 'false'))
    defaultToOAuthAuthentication: bool(readEnvironmentVariable('azureStorageDefaultOAuth', 'false'))
    minimumTlsVersion: readEnvironmentVariable('azureStorageMinimumTlsVersion', '__null__')
    eventGridTopicResourceGroup: readEnvironmentVariable('stdVirusScanListenerEventGridTopicRG', '__null__')
    eventGridTopicName: readEnvironmentVariable('stdVirusScanListenerEventGridTopicName', '__null__')
    malwareScanningCapGBPerMonth: int(readEnvironmentVariable('envStorageAccountMalwareScanningCapGBPerMonth', '0'))
    networkAcls: {
      bypass:readEnvironmentVariable('azureStorageNetworkAclsBypass', '__null__')
      defaultAction: readEnvironmentVariable('azureStorageNetworkAclsDefaultAction', '__null__')
    }
    accountType: readEnvironmentVariable('azureStorageType', '__null__')
    keyvaultName: readEnvironmentVariable('AzureKeyVaultNameSecondary', '__null__')
    fileServices: {}
    tableServices: {}
    blobServices: {
      restorepolicyenabled: bool(readEnvironmentVariable('azureStorageIsContainerRestoreEnabled', 'false'))
      corsRules: json(readEnvironmentVariable('azureStorageBlobsCors', '[]'))
      containers: json(readEnvironmentVariable('azureStorageBlobs', '[]'))

    }
  }
]

param secrets = [
  {
    keyvaultName: readEnvironmentVariable('AzureKeyVaultNameSecondary', '__null__')
    name: 'StorageAccountKey'
  }
  {
    keyvaultName: readEnvironmentVariable('AzureKeyVaultNameSecondary', '__null__')
    name: 'StorageAccountAccessKey'
  }
]
