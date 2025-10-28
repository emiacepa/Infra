param elasticPool object
param databaseNames string
param sqlDatabaseAlerts array

module sqlElasticDatabases 'ts/modules:ms.resourceconnector.sql.server.database:0.11.2247' = [
  for databaseName in split(databaseNames, ','): {
    scope: resourceGroup(elasticPool.serverResourceGroup)
    name: '${trim(databaseName)}-Deploy'
    params: {
      availabilityZone: -1
      name: trim(databaseName)
      serverName: elasticPool.serverName      
      zoneRedundant: false
      secondaryType: 'Geo'
      maxSizeBytes: elasticPool.DbMaxSize
      sku: {
        name: 'ElasticPool'
        tier: 'Standard'
        capacity: 0
      }
      elasticPoolResourceId: resourceId(
        elasticPool.serverResourceGroup,
        'Microsoft.Sql/servers/elasticPools',
        elasticPool.serverName,
        elasticPool.poolName
      )
    }
  }
]

var expandedAlerts = [
  for databaseName in split(databaseNames, ','): [
    {
      name: '${sqlDatabaseAlerts[0].name}-${trim(databaseName)}'
      targetDatabase: trim(databaseName)
      databaseAlert: sqlDatabaseAlerts[0]
    }
    {
      name: '${sqlDatabaseAlerts[1].name}-${trim(databaseName)}'
      targetDatabase: trim(databaseName)
      databaseAlert: sqlDatabaseAlerts[1]
    }
  ]
]

module metricAlerts 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for alert in flatten(expandedAlerts): {
    name: alert.name
    dependsOn: [
      sqlElasticDatabases
    ]
    params: {
      alertDescription: alert.databaseAlert.description
      name: alert.name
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
