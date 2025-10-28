using '../ServiceBus.bicep'

param queues = json(readEnvironmentVariable('sbVirusScanEntities', '[]')).queues
param topics = json(readEnvironmentVariable('sbVirusScanEntities', '[]')).topics
param subscriptions = json(readEnvironmentVariable('sbVirusScanEntities', '[]')).subscriptions
param namespaces = [
  {
    name: readEnvironmentVariable('sbVirusScanName', '__null__')
    minimumTlsVersion: '1.2'
    zoneRedundant: bool(readEnvironmentVariable(
      readEnvironmentVariable('serviceBusZoneRedundant', '__null__'),
      'false'
    ))
    keyVault: {
      name: readEnvironmentVariable('KeyvaultName', '__null__')
      secretName: readEnvironmentVariable(
        readEnvironmentVariable('sbVirusScanSecretName', '__null__'),
        'VirusScanBus'
      )
    }
  }
]

param metricAlerts = [
  {
    name: 'High active message count'
    metricName: 'ActiveMessages'
    description: 'Service bus queue/topic has a high active message count. Please see the dimensions entity name for information on which queue/topic is effected.'
    threshold: 5
    metricNamespace: 'microsoft.servicebus/namespaces'
    operator: 'GreaterThan'
    TimeAggregation: 'Average'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 3
    actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
    targetServiceBus: readEnvironmentVariable('sbVirusScanName', '__null__')
    genericResourceGroup: readEnvironmentVariable('GenericResourceGroupName', '__null__')
  }
  {
    name: 'High dead-letter count'
    metricName: 'DeadletteredMessages'
    description: 'Service bus queue/topic has a high dead-letter count. Please see the dimensions entity name for information on which queue/topic is effected.'
    threshold: 5
    metricNamespace: 'microsoft.servicebus/namespaces'
    operator: 'GreaterThan'
    TimeAggregation: 'Average'
    criterionType: 'StaticThresholdCriterion'
    alertSeverity: 3
    actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
    targetServiceBus: readEnvironmentVariable('sbVirusScanName', '__null__')
    genericResourceGroup: readEnvironmentVariable('GenericResourceGroupName', '__null__')
  }
]
