using '../../AppService.bicep'

param webSites = [
  {
    name: 'ig-readEnvironmentVariable('region', '__null__')-readEnvironmentVariable('environmentName', '__null__')-readEnvironmentVariable('AppPrefix', '__null__')readEnvironmentVariable('AppName', '__null__')-drools-api'
    serverFarmName: readEnvironmentVariable('WebHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('ApiAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('ApiSlotAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('apiNetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: json(readEnvironmentVariable('ApiConnectionStrings', '[]'))
    corsValue: json(readEnvironmentVariable('ApiCorsValueSecondary', '[]'))
    corsAccessControl: readEnvironmentVariable('ApiCorsAccessControl', '__null__')
    VnetResourceGroup: readEnvironmentVariable('VnetResourceGroup', '__null__')
    VnetName: readEnvironmentVariable('VnetName', '__null__')
    SubnetName: readEnvironmentVariable('SubnetName', '__null__')
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__') 
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
