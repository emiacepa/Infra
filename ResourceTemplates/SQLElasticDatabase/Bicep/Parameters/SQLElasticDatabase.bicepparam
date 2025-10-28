using '../SQLElasticDatabase.bicep'

param databaseNames = readEnvironmentVariable('databaseNames', '__null__')

param elasticPool = {
  serverResourceGroup: readEnvironmentVariable('DbResourceGroupName', '__null__')
  serverName: readEnvironmentVariable('sqlServerName', '__null__')
  poolName: readEnvironmentVariable('poolName', '__null__')
  DbMaxSize: int(readEnvironmentVariable('DbMaxSizeBytes', '53687091200'))
}

param sqlDatabaseAlerts = [
  {
    name: 'DB-Size'
    metricName: 'storage_percent'
    description: 'Db size is close to maximum'
    threshold: 80
    metricNamespace: 'Microsoft.Sql/servers/databases'
    operator: 'GreaterThan'
    TimeAggregation: 'Maximum'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 2
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
    targetServer: readEnvironmentVariable('sqlServerName', '__null__')
    genericResourceGroup: readEnvironmentVariable('DbResourceGroupName', '__null__')
  }
  {
    name: 'DB-DTU'
    metricName: 'dtu_consumption_percent'
    description: 'High DTU count'
    threshold: 80
    metricNamespace: 'Microsoft.Sql/servers/databases'
    operator: 'GreaterThan'
    TimeAggregation: 'Average'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 2
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
    targetServer: readEnvironmentVariable('sqlServerName', '__null__')
    genericResourceGroup: readEnvironmentVariable('DbResourceGroupName', '__null__')
  }
]
