param cognitiveServices array

module cognitiveService 'ts/modules:ms.resourceconnector.cognitiveservices.account:0.8.0' = [
  for cs in cognitiveServices: {
    name: '${cs.name}-Deploy'
    params: {
      kind: cs.kind
      tags: {
        BillingEntity: 'EU Global Shared'
      }
      name: cs.name
      customSubDomainName: cs.customSubdomainName      
      sku: cs.sku    
      secretsExportConfiguration: {
        accessKey1Name: cs.secretKeyName
        keyVaultResourceId: resourceId('Microsoft.KeyVault/vaults', cs.keyVaultName)
      }
      managedIdentities: {
        systemAssigned: true
      }
      publicNetworkAccess: 'Enabled'
      disableLocalAuth: false
      restrictOutboundNetworkAccess: false
      networkAcls: {
        defaultAction: 'Allow'
      }
    }    
  }
]
