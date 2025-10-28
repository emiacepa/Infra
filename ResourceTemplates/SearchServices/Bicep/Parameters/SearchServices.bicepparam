using './../SearchServices.bicep'

param searchServices = [
  {
    name: readEnvironmentVariable('searchServicesName', '__null__')
    replicaCount: int(readEnvironmentVariable('CgntSrchRepCnt', '0'))
    sku: 'basic'
    networkRuleSet: {
      ipRules: []
      bypass: 'None'
    }
    authOptions: {
      apiKeyOnly: {}
    }
  }
]
