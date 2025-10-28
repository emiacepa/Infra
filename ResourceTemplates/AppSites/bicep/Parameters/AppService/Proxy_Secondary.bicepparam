using '../../AppService.bicep'

param kvResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param webSites = [
  {
    name: readEnvironmentVariable('secondaryProxyName', '__null__')
    serverFarmName: readEnvironmentVariable('SecondaryProxyHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('proxyAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('proxyAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('secondaryProxynetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: []
    corsValue: json(readEnvironmentVariable('ProxyCorsValueSecondary', '[]'))
    corsAccessControl: readEnvironmentVariable('ProxyCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')  
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
