using '../../Function.bicep'

param storageResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param kvResourceGroupName = readEnvironmentVariable('SecondaryResourceGroupName', '__null__')
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
param AppInsightsUniqueInstance = readEnvironmentVariable('AppInsightsUniqueInstance', '__null__') == 'true'

param webSites = [
  {
    name: readEnvironmentVariable('frameworkFunctionsNameSecondary', '__null__')
    insightsName: readEnvironmentVariable('envAppInsightsNameSecondary', '__null__')
    location: readEnvironmentVariable('replicationAzureLocation', '__null__')
    serverFarmName: readEnvironmentVariable('SecondaryConsumptionHostingPlanName', '__null__')
    appSettingsAdditional: readEnvironmentVariable('FunctionAppSettingsAdditional', '__null__')
    kind: 'functionapp'
    siteConfig: {
      alwaysOn: readEnvironmentVariable('frameworkFunctionsAlwaysOn', '__null__')
      connectionStrings: json(readEnvironmentVariable('FunctionConnectionStrings', '[]'))
      use32BitWorkerProcess: readEnvironmentVariable('frameworkFunctionsuse32Bit', '__null__')
      netFrameworkVersion: readEnvironmentVariable(
        'FunctionNetFrameworkVersion',
        'v8.0'
      )
      cors: {
        allowedOrigins: json(readEnvironmentVariable('frameworkFunctionsCorsValueSecondary', '[]'))
        supportCredentials: readEnvironmentVariable('frameworkFunctionsCorsAccessControl', '__null__')
      }
      ftpsState: 'Disabled'
    }
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    keyvaultName: readEnvironmentVariable('AZUREKEYVAULTNAMESECONDARY', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    appSettings: toObject(
        json(readEnvironmentVariable('FunctionAppSettings', '[]')),
      setting => setting.name,
      setting => setting.value
    )
  }
]

param tests = json(readEnvironmentVariable('FunctionWebTestsSecondary', '[]'))

param StorageAccountAccessKey = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  'StorageAccountAccessKey'
)
