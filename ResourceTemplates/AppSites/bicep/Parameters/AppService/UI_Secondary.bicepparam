using '../../AppService.bicep'

param kvResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param webSites = [
  {
    name: readEnvironmentVariable('secondaryUIName', '__null__')
    serverFarmName: readEnvironmentVariable('SecondaryWebHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('UiAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('UiAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('UiNetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: []
    corsValue: json(readEnvironmentVariable('UiCorsValueSecondary', '[]'))
    corsAccessControl: readEnvironmentVariable('UiCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
