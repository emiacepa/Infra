param elasticPools array
param elasticPoolAlerts array

module elasticPool 'ts/modules:ms.resourceconnector.sql.server.elasticpool:0.11.2247' = [
  for pool in elasticPools: {
    name: '${pool.name}-Deploy'
    params: {
      availabilityZone: -1
      name: pool.name
      serverName: pool.sqlServerName
      sku: pool.sku
      maxSizeBytes: pool.maxSizeBytes
      perDatabaseSettings: pool.perDatabaseSettings
      zoneRedundant: false
    }
  }
]

module metricAlerts 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for alert in elasticPoolAlerts: {
    name: '${elasticPools[0].name}${alert.metricName}-Deploy'
    params: {
      alertDescription: alert.description
      name: '${elasticPools[0].name} - ${alert.name}'
      autoMitigate: true
      severity: alert.alertSeverity
      targetResourceType: alert.metricNamespace
      scopes: [
        resourceId(
          'Microsoft.Sql/servers/elasticpools',
          elasticPools[0].sqlServerName,
          elasticPools[0].name
        )
      ]
      criterias: [
        {
          threshold: alert.threshold
          name: alert.name
          metricNamespace: alert.metricNamespace
          metricName: alert.metricName
          operator: alert.operator
          timeAggregation: alert.TimeAggregation
          criterionType: alert.criterionType
        }
      ]
      actions: [
        {
          actionGroupId: resourceId(
            'microsoft.insights/actionGroups',
            alert.actionGroupName
          )
        }
      ]
    }
  }
]
