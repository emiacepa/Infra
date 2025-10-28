using '../SQLElasticPool.bicep'

param elasticPools = [
  {
    name: readEnvironmentVariable('poolName', '__null__')
    sqlServerName: readEnvironmentVariable('sqlServerReplicationName', '__null__')
    sku: {
      name: 'StandardPool'
      tier: 'Standard'
      capacity: int(readEnvironmentVariable('poolSkuDtuCapacity', '100'))
    }
    perDatabaseSettings: {
      minCapacity: readEnvironmentVariable('poolDbDtuMin', '0')
      maxCapacity: readEnvironmentVariable('poolDbDtuMax', '100')
    }
    maxSizeBytes: int(readEnvironmentVariable('poolDbByteSize', '107374182400'))
  }
]


param elasticPoolAlerts = [
  {
    name: ' - Elastic Pool size alert'
    metricName: 'storage_percent'
    description: 'Elastic pool size is close to maximum'
    threshold: 80
    metricNamespace: 'Microsoft.Sql/servers/elasticpools'
    operator: 'GreaterThan'
    TimeAggregation: 'Average'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 2
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
  }
  {
    name: ' - Elastic Pool DTU alert'
    metricName: 'dtu_consumption_percent'
    description: 'Elastic pool high DTU count'
    threshold: 80
    metricNamespace: 'Microsoft.Sql/servers/elasticpools'
    operator: 'GreaterThan'
    TimeAggregation: 'Average'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 2
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
  }
]
