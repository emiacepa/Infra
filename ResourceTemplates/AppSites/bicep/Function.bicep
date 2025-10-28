param webSites array
param StorageAccountAccessKey string
param tests object
param location string = resourceGroup().location
param storageResourceGroupName string = resourceGroup().name
param kvResourceGroupName string = resourceGroup().name
param kvsharedResourceGroupName string = resourceGroup().name
param AppInsightsUniqueInstance bool = false

module webSite 'ts/modules:ms.resourceconnector.web.site:0.4.2212' = [
  for ws in webSites: {
    name: '${ws.name}-Deploy'
    params: {
      name: ws.name
      kind: ws.kind
      storageAccountRequired: true
      serverFarmResourceId: resourceId(
        'Microsoft.Web/serverFarms',
        ws.serverFarmName
      )
      storageAccountResourceId: resourceId(
        storageResourceGroupName,
        'Microsoft.Storage/storageAccounts',
        ws.storageAccountName
      )
      containerSize: 1536
      dailyMemoryTimeQuota: 0
      httpsOnly: true
      http20Enabled: true
      siteConfig: ws.siteConfig
      appSettingsKeyValuePairs: union(ws.appSettings, {
        WEBSITE_CONTENTAZUREFILECONNECTIONSTRING: StorageAccountAccessKey
      })
      managedIdentities: {
        systemAssigned: true
      }
    }
  }
]

module keyVaultAccessPolicies 'ts/modules:ms.resourceconnector.keyvault.vault.accesspolicy:0.11.0' = [
  for ws in webSites: {
    name: '${ws.name}-AP'
    scope: resourceGroup(kvResourceGroupName)
    dependsOn: [
      webSite[indexOf(webSites, ws)]
    ]
    params: {
      keyVaultName: ws.keyVaultName
      accessPolicies: [
        {
          objectId: webSite[indexOf(webSites, ws)].outputs.systemAssignedMIPrincipalId
          permissions: {
            secrets: [
              'get'
              'list'
            ]
          }
          tenantId: subscription().tenantId
        }
      ]
    }
  }
]

module keyVaultAccessPoliciesSahred 'ts/modules:ms.resourceconnector.keyvault.vault.accesspolicy:0.11.0' = [
  for ws in webSites: {
    name: '${ws.name}-APShared'
    scope: resourceGroup(kvsharedResourceGroupName)
    dependsOn: [
      webSite[indexOf(webSites, ws)]
    ]
    params: {
      keyVaultName: ws.sharedKeyVaultName
      accessPolicies: [
        {
          objectId: webSite[indexOf(webSites, ws)].outputs.systemAssignedMIPrincipalId
          permissions: {
            secrets: [
              'get'
              'list'
            ]
          }
          tenantId: subscription().tenantId
        }
      ]
    }
  }
]

resource webTests 'Microsoft.Insights/webtests@2022-06-15' = [
  for test in tests.webTests:  if (!AppInsightsUniqueInstance)  {
    name: 'PingTest-${webSites[0].name}-${test.name}'
    location: location
    tags: {
      'hidden-link:/subscriptions/${subscription().subscriptionId}/resourceGroups/${resourceGroup().name}/providers/Microsoft.Insights/components/${webSites[0].insightsName}': 'Resource'
    }
    properties: {
      SyntheticMonitorId: 'PingTest-${webSites[0].name}-${test.name}'
      Name: 'PingTest-${webSites[0].name}-${test.name}'
      Description: 'Basic ping test'
      Enabled: true
      Frequency: 300
      Timeout: 120
      Kind: 'ping'
      RetryEnabled: true
      Locations: test.locations
      Configuration: {
        WebTest: '<WebTest xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns="http://microsoft.com/schemas/VisualStudio/TeamTest/2010" Name="PingTest-${webSites[0].name}-${test.name}" Id="${guid('webTest-${webSites[0].name}-${test.name}')}" Enabled="True" CssProjectStructure="" CssIteration="" Timeout="120" WorkItemIds="" Description="Basic ping test" CredentialUserName="" CredentialPassword="" PreAuthenticate="True" Proxy="default" StopOnError="False" RecordedResultFile="" ResultsLocale=""><Items><Request Method="GET" Guid="${guid('request-${webSites[0].name}-${test.name}')}" Version="1.1" Url="${test.path}" ThinkTime="0" Timeout="300" ParseDependentRequests="True" FollowRedirects="True" RecordResult="True" Cache="False" ResponseTimeGoal="0" Encoding="utf-8" ExpectedHttpStatusCode="200" ExpectedResponseUrl="" ReportingName="" IgnoreHttpStatusCode="False" /></Items></WebTest>'
      }
    }
  }
]
