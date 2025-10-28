using '../AppServicePlan.bicep'

param serverFarms = [
  {
    name: readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')
    skuCapacity: 1
    skuName: readEnvironmentVariable('AuxiliaryHostingPlanSkuCode', '__null__')
    reserved: bool(readEnvironmentVariable('SecondaryAuxiliaryHostingPlanIsLinux', 'false'))
    kind: 'App'
    location: readEnvironmentVariable('replicationAzureLocation', '__null__')
    zoneRedundant: bool(readEnvironmentVariable('WebHostingPlanIsZoneRedundant', 'false'))
  }
]

param serverFarmsAlerts = [

    {
      name: '${readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')}-CpuPercentage'
      metricName: 'CpuPercentage'
      description: 'The average CPU percentage for the service plan is high'
      threshold: '65'
      evalWindow: 'PT15M'
      evalFreq: 'PT5M'
      metricNamespace: 'Microsoft.Web/serverfarms'
      Operator: 'GreaterThan'
      TimeAggregation: 'Average'
      criterionType: 'StaticThresholdCriterion'
      alertSeverity: int(readEnvironmentVariable('AuxiliaryHostingPlanAlertSeverity', '0'))
      GenericResourceGroupName: readEnvironmentVariable('secondaryGenericResourceGroupName', '__null__')
      actionGroupName: readEnvironmentVariable('actionGroupNameSecondary', '__null__')
      targetServerFarm: readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')
      serverFarmresourceGroupName: readEnvironmentVariable('SECONDARYRESOURCEGROUPNAME', '__null__')

    }
    {
      name: '${readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')}-MemoryPercentage'
      metricName: 'MemoryPercentage'
      description: 'The average Memory percentage for the service plan is high'
      threshold: '80'
      evalWindow: 'PT15M'
      evalFreq: 'PT5M'
      metricNamespace: 'Microsoft.Web/serverfarms'
      Operator: 'GreaterThan'
      TimeAggregation: 'Average'
      criterionType: 'StaticThresholdCriterion'
      alertSeverity: int(readEnvironmentVariable('AuxiliaryHostingPlanAlertSeverity', '0'))
      GenericResourceGroupName: readEnvironmentVariable('secondaryGenericResourceGroupName', '__null__')
      actionGroupName: readEnvironmentVariable('actionGroupNameSecondary', '__null__')
      targetServerFarm: readEnvironmentVariable('SecondaryAuxiliaryHostingPlanName', '__null__')
      serverFarmresourceGroupName: readEnvironmentVariable('SECONDARYRESOURCEGROUPNAME', '__null__')
    }

]
