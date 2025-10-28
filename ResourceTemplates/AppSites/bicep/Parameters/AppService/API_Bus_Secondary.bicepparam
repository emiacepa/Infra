using '../../AppService.bicep'

param kvResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param webSites = [
  {
    name: 'ig-readEnvironmentVariable('replicationRegion', '__null__')-readEnvironmentVariable('environmentName', '__null__')-readEnvironmentVariable('AppPrefix', '__null__')readEnvironmentVariable('AppName', '__null__')-bus-api'
    serverFarmName: readEnvironmentVariable('SecondaryWebHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('ApiAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('ApiSlotAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('apiNetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: []
    corsValue: json(readEnvironmentVariable('ApiCorsValueSecondary', '[]'))
    corsAccessControl: readEnvironmentVariable('ApiCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param accessPolicies = [

]
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
