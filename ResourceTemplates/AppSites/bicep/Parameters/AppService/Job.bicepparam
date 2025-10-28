using '../../AppService.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('jobsName', '__null__')
    serverFarmName: readEnvironmentVariable('AuxiliaryHostingPlanName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    currentStack: 'dotnet'
    appSettings: readEnvironmentVariable('JobsAppSettings', '__null__')
    kind: 'app'
    SlotName: 'Staging'
    SlotAppSettings: readEnvironmentVariable('JobsAppSettings', '__null__')
    netFrameworkVersion: readEnvironmentVariable('JobsnetFrameworkVersion', '__null__')
    minTlsVersion: readEnvironmentVariable('minTlsVersion', '__null__')
    connectionStrings: json(readEnvironmentVariable('JobsConnectionStrings', '[]'))
    corsValue: json(readEnvironmentVariable('JobsCorsValue', '[]'))
    corsAccessControl: readEnvironmentVariable('JobsCorsAccessControl', '__null__')
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    alwayson: 'true'
    webSocketsEnabled: readEnvironmentVariable('webSocketsEnabled', '__null__')
  }
]
param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
