using '../../AppService.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('proxyName', '__null__')
    serverFarmName: readEnvironmentVariable('ProxyHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('proxyAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('proxyAppSettings', '__null__')
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    netFrameworkVersion: readEnvironmentVariable('proxynetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: []
    corsValue: json(readEnvironmentVariable('ProxyCorsValue', '[]'))
    corsAccessControl: readEnvironmentVariable('ProxyCorsAccessControl', '__null__')
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
