param searchServices array

module SearchService 'ts/modules:ms.resourceconnector.search.service:0' = [
  for ss in searchServices: {
    name: '${ss.name}-Deploy'
    params: {
      name: ss.name
      sku: 'basic'
      replicaCount: ss.replicaCount
      partitionCount:  1
      hostingMode: 'default'
      publicNetworkAccess: 'Enabled'
      networkRuleSet: {
            ipRules: []
            bypass: 'None'
          }
      disableLocalAuth: false
      authOptions: {
            apiKeyOnly: {}
          }
      semanticSearch: 'disabled'
    }
  }
]
