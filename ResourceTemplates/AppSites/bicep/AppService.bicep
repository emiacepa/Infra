param webSites array
param enablevNetInt bool = false
param kvResourceGroupName string = resourceGroup().name
param kvsharedResourceGroupName string = resourceGroup().name

module webSite 'ts/modules:ms.resourceconnector.web.site:0.4.2212' = [
  for ws in webSites: {
    name: '${ws.name}-Deploy'
    params: {
      name: ws.name
      kind: ws.kind
      storageAccountRequired: true
      serverFarmResourceId: 'subscriptions/${subscription().subscriptionId}/resourceGroups/${resourceGroup().name}/providers/Microsoft.web/serverfarms/${ws.serverFarmName}'
      storageAccountResourceId: 'subscriptions/${subscription().subscriptionId}/resourceGroups/${resourceGroup().name}/providers/Microsoft.storage./storageaccounts/${ws.storageAccountName}'
      http20Enabled: true
      httpsOnly: true
      clientAffinityEnabled: false
      managedIdentities: {
        systemAssigned: true
      }
      siteConfig: {
        alwaysOn: true
        webSocketsEnabled: ws.webSocketsEnabled == '__null__'
          ? false
          : ws.webSocketsEnabled
        appSettingsKeyValuePairs: ws.AppSettings
        use32BitWorkerProcess: false
        netframeworkVersion: ws.netframeworkVersion == '__null__'
          ? 'v8.0'
          : ws.netframeworkVersion
        minTlsVersion: ws.minTlsVersion == '__null__'
          ? '1.2'
          : ws.minTlsVersion
        connectionStrings: ws.connectionStrings
        ftpsState: 'Disabled'
        cors: {
          allowedOrigins: ws.corsValue
          supportCredentials: ws.corsAccessControl
        }
        metadata: [
          {
            name: 'CURRENT_STACK'
            value: ws.currentStack
          }
        ]
      }
      slots: [
        {
          name: ws.slotname
          privateEndpoints: []
          roleAssignments: []
          managedIdentities: {
            systemAssigned: true
          }
          siteConfig: {
            alwaysOn: false
            use32BitWorkerProcess: false
            netframeworkVersion: ws.netframeworkVersion == '__null__'
              ? 'v8.0'
              : ws.netframeworkVersion
            appSettingsKeyValuePairs: ws.SlotAppSettings
            connectionStrings: ws.connectionStrings
            cors: {
              allowedOrigins: ws.corsValue
              supportCredentials: ws.corsAccessControl
            }
            metadata: [
              {
                name: 'CURRENT_STACK'
                value: ws.currentStack
              }
            ]
            http20Enabled: true
            httpsOnly: true
            ftpState: 'Disabled'
          }
          hybridConnectionRelays: []
        }
      ]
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

module keyVaultAccessPoliciesShared 'ts/modules:ms.resourceconnector.keyvault.vault.accesspolicy:0.11.0' = [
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

resource WebSiteName_virtualNetwork 'Microsoft.Web/sites/config@2024-04-01' = [
  for ws in webSites: if (enablevNetInt) {
    name: '${ws.name}/virtualNetwork'
    dependsOn: [
      webSite[indexOf(webSites, ws)]
    ]
    properties: {
      subnetResourceId: '${resourceId(ws.VnetResourceGroup,'Microsoft.Network/virtualNetworks',ws.VnetName)}/subnets/${ws.SubnetName}'
      isSwift: true
    }
  }
]
