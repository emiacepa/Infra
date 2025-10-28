param serverFarms array
param serverFarmsAlerts array

module serverFarm 'ts/modules:ms.resourceconnector.web.serverfarm:0.2.0' = [
  for sf in serverFarms: {
    name: '${sf.name}-Deploy'
    params: {
      name: sf.name
      kind: sf.kind
      skuCapacity: sf.skuCapacity
      skuName: sf.skuName
      reserved: sf.reserved
      location: sf.location
      zoneRedundant:sf.zoneRedundant
    }
  }
]

module metricAlerts 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for sfa in serverFarmsAlerts: {
    name: sfa.name
    dependsOn: [
      serverFarm
    ]
    params: {
      alertDescription: sfa.description
      name: sfa.name
      autoMitigate: true
      severity: sfa.alertSeverity
      targetResourceType: sfa.metricNamespace
      scopes: [
        resourceId(
          sfa.serverFarmresourceGroupName,
          'Microsoft.Web/serverfarms',
          sfa.targetServerFarm
        )
      ]
      criterias: [
        {
          threshold: sfa.threshold
          name: sfa.name
          metricNamespace: sfa.metricNamespace
          metricName: sfa.metricName
          operator: sfa.operator
          timeAggregation: sfa.TimeAggregation
          criterionType: sfa.criterionType
        }
      ]
      actions: [
        {
          actionGroupId: resourceId(
            sfa.GenericResourceGroupName,
            'microsoft.insights/actionGroups',
            sfa.actionGroupName
          )
        }
      ]
    }
  }
]
