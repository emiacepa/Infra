param namespaces array
param topics array
param queues array
param subscriptions array
param metricAlerts array

module serviceBusNamespace 'ts/modules:ms.resourceconnector.servicebus.namespace:0.10' = [
  for namespace in namespaces: {
    name: '${namespace.name}-namespace-deployment'
    params: {
      name: namespace.name
      skuObject: {
        name: 'Standard'
        capacity: 1
      }
      disableLocalAuth: false
      minimumTlsVersion: '1.2'
      zoneRedundant: bool(namespace.zoneRedundant)
    }
  }
]

module ServiceBusQueues 'ts/modules:ms.resourceconnector.servicebus.namespace.queue:0.10' = [
  for queue in queues: {
    name: 'queue-${queue.name}-deployment'
    params: {
      namespaceName: namespaces[0].name
      name: queue.name
      defaultMessageTimeToLive: queue.ttl
      deadLetteringOnMessageExpiration: false
    }
    dependsOn: [
      serviceBusNamespace
    ]
  }
]

module ServiceBusTopics 'ts/modules:ms.resourceconnector.servicebus.namespace.topic:0.10' = [
  for topic in topics: {
    name: 'topic-${topic.name}-deployment'
    params: {
      namespaceName: namespaces[0].name
      name: topic.name
      requiresDuplicateDetection: false
      supportOrdering: true
      autoDeleteOnIdle: 'P10675199DT2H48M5.4775807S'
    }
    dependsOn: [
      serviceBusNamespace
    ]
  }
]

module ServiceBusSubscriptions 'ts/modules:ms.resourceconnector.servicebus.namespace.topic.subscription:0.10' = [
  for (subscription, index) in subscriptions: {
    name: '${subscription.topic}-sub-${index}'
    params: {
      namespaceName: namespaces[0].name
      topicName: subscription.topic
      name: subscription.name
      defaultMessageTimeToLive: 'P14D'
      deadLetteringOnMessageExpiration: false
      deadLetteringOnFilterEvaluationExceptions: false
      lockDuration: 'PT30S'
      enableBatchedOperations: false
      autoDeleteOnIdle: 'P10675199DT2H48M5.4775807S'
    }
    dependsOn: [
      ServiceBusTopics
    ]
  }
]

module serviceBusMetricAlerts 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for alert in metricAlerts: {
    name: '${alert.targetServiceBus}-${alert.metricName}Count'
    dependsOn: [
      serviceBusNamespace
    ]
    params: {
      alertDescription: alert.description
      name: '${alert.targetServiceBus}-${alert.metricName}Count'
      autoMitigate: true
      severity: alert.alertSeverity
      targetResourceType: alert.metricNamespace
      scopes: [
        resourceId('Microsoft.ServiceBus/namespaces', alert.targetServiceBus)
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
          dimensions: [
            {
              name: 'EntityName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
        }
      ]
      actions: [
        {
          actionGroupId: resourceId(
            alert.genericResourceGroup,
            'microsoft.insights/actionGroups',
            alert.actionGroupName
          )
        }
      ]
    }
  }
]

resource keyVaultSecretAuthKey 'Microsoft.KeyVault/vaults/secrets@2024-11-01' = [
  for namespace in namespaces: {
    name: '${namespace.keyVault.name}/${namespace.keyVault.secretName}AuthKey'
    tags: {
      displayName: 'Service Bus Connection String'
    }
    properties: {
      value: listKeys(
        resourceId(
          'Microsoft.ServiceBus/namespaces/authorizationRules',
          namespace.name,
          'RootManageSharedAccessKey'
        ),
        '2024-01-01'
      ).primaryConnectionString
    }
    dependsOn: [
      serviceBusNamespace[indexOf(namespaces, namespace)]
    ]
  }
]
resource keyVaultSecretAccessKey 'Microsoft.KeyVault/vaults/secrets@2024-11-01' = [
  for namespace in namespaces: {
    name: '${namespace.keyVault.name}/${namespace.keyVault.secretName}AccessKey'
    tags: {
      displayName: 'Service Bus Primary Key'
    }
    properties: {
      value: listKeys(
        resourceId(
          'Microsoft.ServiceBus/namespaces/authorizationRules',
          namespace.name,
          'RootManageSharedAccessKey'
        ),
        '2024-01-01'
      ).primaryKey
    }
    dependsOn: [
      serviceBusNamespace[indexOf(namespaces, namespace)]
    ]
  }
]
