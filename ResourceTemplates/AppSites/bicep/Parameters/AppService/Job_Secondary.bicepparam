using '../../AppService.bicep'


param kvResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param webSites = [
  {
    name: readEnvironmentVariable('secondaryJobsName', '__null__')
    serverFarmName: readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('ApiAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('JobsAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('apiNetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: json(readEnvironmentVariable('JobsConnectionStrings', '[]'))
    corsValue: json(readEnvironmentVariable('JobsCorsValueSecondary', '[]'))
    corsAccessControl: readEnvironmentVariable('JobsCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
