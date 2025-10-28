param signalRs array

resource notificationFunction 'Microsoft.Web/sites@2024-04-01' existing = {
  name: '${signalRs[0].upstreamTemplateResource}'
}

var signalRExtensionKey = listKeys(
  '${notificationFunction.id}/host/default',
  '${notificationFunction.apiVersion}'
).systemKeys.signalr_extension

module signalR 'ts/modules:ms.resourceconnector.signalrservice.signalr:0.6.0' = [
  for sr in signalRs: {
    name: '${sr.name}-deployment'
    params: {
      name: sr.name
      clientCertEnabled: false
      disableAadAuth: false
      disableLocalAuth: false
      upstreamTemplatesToEnable: sr.enableUpstreamUrls
        ? [
            {
              hubPattern: '*'
              eventPattern: '*'
              categoryPattern: '*'
              urlTemplate: 'https://${notificationFunction.name}.azurewebsites.net/runtime/webhooks/signalr?code=${signalRExtensionKey}'
              auth: {
                type: 'None'
              }
            }
          ]
        : []
      features: [
        {
          flag: 'ServiceMode'
          value: '${sr.serviceMode}'
          properties: {}
        }
        {
          flag: 'EnableConnectivityLogs'
          value: 'True'
          properties: {}
        }
        {
          flag: 'EnableMessagingLogs'
          value: 'False'
          properties: {}
        }
        {
          flag: 'EnableLiveTrace'
          value: 'False'
          properties: {}
        }
      ]
      kind: 'SignalR'
      networkAcls: {
        defaultAction: 'Deny'
        publicNetwork: {
          allow: [
            'ServerConnection'
            'ClientConnection'
            'RESTAPI'
            'Trace'
          ]
        }
        privateEndpoints: []
      }
      publicNetworkAccess: 'Enabled'
      sku: 'Standard_S1'
    }
  }
]

resource keyVaultSecret 'Microsoft.KeyVault/vaults/secrets@2024-11-01' = [
  for (sr, i) in signalRs: {
    name: '${sr.keyvaultName}/logSignalR'
    tags: resourceGroup().tags
    properties: {
      value: 'Endpoint=https://${sr.name}.service.signalr.net;AccessKey=${listKeys(resourceId('Microsoft.SignalRService/signalR', sr.name), '2024-03-01').primaryKey};Version=1.0;'
    }
    dependsOn: [
      signalR
    ]
  }
]

resource keyVaultSecretConnString 'Microsoft.KeyVault/vaults/secrets@2024-11-01' = [
  for sr in signalRs: {
    name: '${sr.keyvaultName}/connectionStringSignalR'
    tags: resourceGroup().tags
    properties: {
      value: listKeys(
        resourceId('Microsoft.SignalRService/signalR', sr.name),
        '2024-03-01'
      ).primaryKey
    }
    dependsOn: [
      signalR[indexOf(signalRs, sr)]
    ]
  }
]
