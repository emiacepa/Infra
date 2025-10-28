using '../../Function.bicep'

param storageResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')
param kvResourceGroupName = readEnvironmentVariable('SecondaryResourceGroupName', '__null__')
param kvsharedResourceGroupName = readEnvironmentVariable('stdReplicationResourceGroupName', '__null__')
param AppInsightsUniqueInstance = readEnvironmentVariable('AppInsightsUniqueInstance', '__null__') == 'true'


param webSites = [
  {
    name: readEnvironmentVariable('secondaryBffName', '__null__')
    insightsName: readEnvironmentVariable('envAppInsightsNameSecondary', '__null__')
    location: readEnvironmentVariable('azureLocation', '__null__')
    serverFarmName: readEnvironmentVariable('SecondaryProxyHostingPlanName', '__null__')
    appSettingsAdditional: readEnvironmentVariable('BffAppSettingsReplicationAdditional', '__null__')
    kind: 'functionapp'
    siteConfig: {
      alwaysOn: readEnvironmentVariable('BffAlwaysOn', '__null__')
      connectionStrings: json(readEnvironmentVariable('BffConnectionStrings', '[]'))
      use32BitWorkerProcess: readEnvironmentVariable('BffUse32Bit', '__null__')
      netFrameworkVersion: readEnvironmentVariable(
        'FunctionNetFrameworkVersion',
        'v8.0'
      )
      cors: {
        allowedOrigins: json(readEnvironmentVariable('bffCorsValueSecondary', '[]'))
        supportCredentials: readEnvironmentVariable('bffCorsAccessControl', '__null__')
      }
      ftpsState: 'Disabled'
    }
    storageAccountName: readEnvironmentVariable('azureStorageName', '__null__')
    keyvaultName: readEnvironmentVariable('AZUREKEYVAULTNAMESECONDARY', '__null__') 
    sharedKeyVaultName: readEnvironmentVariable('SecondaryApplicationSharedKeyVaultName', '__null__')
    appSettings: toObject(
      json(readEnvironmentVariable('BffAppSettingsReplication', '[]')),
      setting => setting.name,
      setting => setting.value
    )
  }
]

param tests = json(readEnvironmentVariable('BffFunctionWebTestsSecondary', '[]'))

param StorageAccountAccessKey = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  'StorageAccountAccessKey'
)
