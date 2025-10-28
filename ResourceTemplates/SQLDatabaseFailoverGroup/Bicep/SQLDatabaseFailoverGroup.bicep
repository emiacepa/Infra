param databaseConfigs array
param databaseNames string
param sqlDatabaseAlerts array

module longTermRetentionPolicies 'ts/modules:ms.resourceconnector.sql.server.database.backuplongtermretentionpolicy:0.11' = [
  for databaseName in split(databaseNames, ','): if (databaseConfigs[0].backup.enabled) {
    name: '${trim(databaseName)}-LongTPolicy-Deploy'
    params: {
      databaseName: trim(databaseName)
      serverName: databaseConfigs[0].serverName
      monthlyRetention: databaseConfigs[0].backup.ltrMonthly
      weeklyRetention: databaseConfigs[0].backup.ltrWeekly
    }
  }
]
module shortTermRetentionPolicies 'ts/modules:ms.resourceconnector.sql.server.database.backupshorttermretentionpolicy:0.11' = [
  for databaseName in split(databaseNames, ','): if (databaseConfigs[0].backup.enabled) {
    name: '${trim(databaseName)}-ShortTPolicy-Deploy'
    params: {
      databaseName: trim(databaseName)
      serverName: databaseConfigs[0].serverName
      retentionDays: int(databaseConfigs[0].backup.pitr)
    }
  }
]

// This is an array of arrays to flatten after. It preserves original properties but allow us to mimic a nested loop over databases and alerts.
var expandedAlerts = [
  for databaseName in split(databaseNames, ','): [
    {
      name: '${sqlDatabaseAlerts[0].name}-${trim(databaseName)}'
      targetDatabase: trim(databaseName)
      databaseAlert: sqlDatabaseAlerts[0] // Keep all original properties in a nested object
    }
    {
      name: '${sqlDatabaseAlerts[1].name}-${trim(databaseName)}'
      targetDatabase: trim(databaseName)
      databaseAlert: sqlDatabaseAlerts[1] // Keep all original properties in a nested object
    }
  ]
]

module metricAlerts 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for alert in flatten(expandedAlerts): {
    // Flatten array
    name: alert.name
    params: {
      alertDescription: alert.databaseAlert.description
      name: alert.name
      autoMitigate: true
      severity: alert.databaseAlert.alertSeverity
      targetResourceType: alert.databaseAlert.metricNamespace
      scopes: [
        resourceId(
          alert.databaseAlert.genericResourceGroup,
          'Microsoft.Sql/servers/databases',
          alert.databaseAlert.targetServer,
          alert.targetDatabase
        )
      ]
      criterias: [
        {
          threshold: alert.databaseAlert.threshold
          name: alert.name
          metricNamespace: alert.databaseAlert.metricNamespace
          metricName: alert.databaseAlert.metricName
          operator: alert.databaseAlert.operator
          timeAggregation: alert.databaseAlert.TimeAggregation
          criterionType: alert.databaseAlert.criterionType
        }
      ]
      actions: [
        {
          actionGroupId: resourceId(
            alert.databaseAlert.genericResourceGroup,
            'microsoft.insights/actionGroups',
            alert.databaseAlert.actionGroupName
          )
        }
      ]
    }
  }
]
