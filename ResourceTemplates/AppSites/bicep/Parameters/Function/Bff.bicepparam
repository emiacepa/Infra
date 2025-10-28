using '../../Function.bicep'

param AppInsightsUniqueInstance = readEnvironmentVariable('AppInsightsUniqueInstance', '__null__') == 'true'
param webSites = [
  {
    name: readEnvironmentVariable('BffName', '__null__')
    insightsName: readEnvironmentVariable('AppInsightsName', '__null__')
    location: readEnvironmentVariable('azureLocation', '__null__')
    serverFarmName: readEnvironmentVariable('ProxyHostingPlanName', '__null__')
    appSettingsAdditional: readEnvironmentVariable('BffAppSettingsAdditional', '__null__')
    kind: 'functionapp'
    siteConfig: {
      alwaysOn: readEnvironmentVariable('BffAlwaysOn', '__null__')
      use32BitWorkerProcess: readEnvironmentVariable('BffUse32Bit', '__null__')
      netFrameworkVersion: readEnvironmentVariable(
        'FunctionNetFrameworkVersion',
        'v8.0'
      )
      cors: {
        allowedOrigins: json(readEnvironmentVariable('bffCorsValue', '[]'))
        supportCredentials: readEnvironmentVariable('bffCorsAccessControl', '__null__')
      }
      ftpsState: 'Disabled'
    }
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__') 
    sharedKeyVaultName: readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__')
    appSettings: toObject(
      json(readEnvironmentVariable('BffAppSettings', '[]')),
      setting => setting.name,
      setting => setting.value
    )
  }
]

param tests = json(readEnvironmentVariable('BffFunctionWebTests', '[]'))

param StorageAccountAccessKey = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  'StorageAccountAccessKey'
)

param kvsharedResourceGroupName = readEnvironmentVariable('stdDbResourceGroupName', '__null__')
