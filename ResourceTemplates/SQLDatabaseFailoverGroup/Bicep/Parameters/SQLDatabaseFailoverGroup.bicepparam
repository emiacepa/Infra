using '../SQLDatabaseFailoverGroup.bicep'

param databaseNames = readEnvironmentVariable('databaseNames', '__null__')
param databaseConfigs = [
  {
    serverName: readEnvironmentVariable('sqlServerReplicationName', '__null__')
    resourceGroupName: readEnvironmentVariable('replicationResourceGroupName', '__null__')
    backup: {
      enabled: bool(bool(readEnvironmentVariable('enableDbBackups', 'false')))
      ltrMonthly: readEnvironmentVariable('dbBackupLtrMonthly', '__null__')
      ltrWeekly: readEnvironmentVariable('dbBackupLtrWeekly', '__null__')
      pitr: readEnvironmentVariable('dbBackupPiTR', '__null__')
    }
  }
]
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
    actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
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
    actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
    targetServer: readEnvironmentVariable('sqlServerName', '__null__')
    genericResourceGroup: readEnvironmentVariable('DbResourceGroupName', '__null__')
  }
]
