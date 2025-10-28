using '../AppServicePlan.bicep'

param serverFarms = [
  {
    name: readEnvironmentVariable('ProxyHostingPlanName', '__null__')
    kind: 'App'
    skuCapacity: 1
    skuName: readEnvironmentVariable('ProxyHostingPlanSkuCode', '__null__')
    reserved: bool(readEnvironmentVariable('ProxyHostingPlanIsLinux', 'false'))
    location: readEnvironmentVariable('azureLocation', '__null__')
    zoneRedundant: bool(readEnvironmentVariable('WebHostingPlanIsZoneRedundant', 'false'))
  }
]

param serverFarmsAlerts = [

    {
      name: '${readEnvironmentVariable('ProxyHostingPlanName', '__null__')}-CpuPercentage'
      metricName: 'CpuPercentage'
      description: 'The average CPU percentage for the service plan is high'
      threshold: '65'
      evalWindow: 'PT15M'
      evalFreq: 'PT5M'
      metricNamespace: 'Microsoft.Web/serverfarms'
      Operator: 'GreaterThan'
      TimeAggregation: 'Average'
      criterionType: 'StaticThresholdCriterion'
      alertSeverity: int(readEnvironmentVariable('ProxyHostingPlanAlertSeverity', '0'))
      GenericResourceGroupName: readEnvironmentVariable('GenericResourceGroupName', '__null__')
      actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
      targetServerFarm: readEnvironmentVariable('ProxyHostingPlanName', '__null__')
      serverFarmresourceGroupName: readEnvironmentVariable('RESOURCEGROUPNAME', '__null__')
    }
    {
      name: '${readEnvironmentVariable('ProxyHostingPlanName', '__null__')}-MemoryPercentage'
      metricName: 'MemoryPercentage'
      description: 'The average Memory percentage for the service plan is high'
      threshold: '80'
      evalWindow: 'PT15M'
      evalFreq: 'PT5M'
      metricNamespace: 'Microsoft.Web/serverfarms'
      Operator: 'GreaterThan'
      TimeAggregation: 'Average'
      criterionType: 'StaticThresholdCriterion'
      alertSeverity: int(readEnvironmentVariable('ProxyHostingPlanAlertSeverity', '0'))
      GenericResourceGroupName: readEnvironmentVariable('GenericResourceGroupName', '__null__')
      actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
      targetServerFarm: readEnvironmentVariable('ProxyHostingPlanName', '__null__')
      serverFarmresourceGroupName: readEnvironmentVariable('RESOURCEGROUPNAME', '__null__')
    }

]

