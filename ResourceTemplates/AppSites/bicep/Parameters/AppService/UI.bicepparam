using '../../AppService.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('UIName', '__null__')
    serverFarmName: readEnvironmentVariable('WebHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('UiAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('UiAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('UinetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: []
    corsValue: json(readEnvironmentVariable('UiCorsValue', '[]'))
    corsAccessControl: readEnvironmentVariable('UiCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
