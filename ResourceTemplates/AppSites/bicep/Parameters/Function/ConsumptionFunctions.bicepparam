using '../../Function.bicep'

param AppInsightsUniqueInstance = readEnvironmentVariable('AppInsightsUniqueInstance', '__null__') == 'true'
param webSites = [
  {
    name: readEnvironmentVariable('frameworkFunctionsName', '__null__')
    insightsName: readEnvironmentVariable('AppInsightsName', '__null__')
    location: readEnvironmentVariable('azureLocation', '__null__')
    serverFarmName: readEnvironmentVariable('ConsumptionHostingPlanName', '__null__')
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
        allowedOrigins: json(readEnvironmentVariable('frameworkFunctionsCorsValue', '[]'))
        supportCredentials: readEnvironmentVariable('frameworkFunctionsCorsAccessControl', '__null__')
      }
      ftpsState: 'Disabled'
    }
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    appSettings: toObject(
        json(readEnvironmentVariable('FunctionAppSettings', '[]')),
      setting => setting.name,
      setting => setting.value
    )
  }
]

param tests = json(readEnvironmentVariable('FunctionWebTests', '[]'))

param StorageAccountAccessKey = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  'StorageAccountAccessKey'
)
param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
