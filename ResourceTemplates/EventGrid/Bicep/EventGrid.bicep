param topicSubscriptions array
param systemTopicSubscriptions array
param destinationObjectResourceGroup string = resourceGroup().name
param sourceObjectResourceGroup string = resourceGroup().name

param deploySystemTopics bool = false
param deployCustomTopics bool = false

module SystemTopic 'ts/modules:ms.resourceconnector.eventgrid.systemtopic:0.4' = [
  for t in systemTopicSubscriptions: if (deploySystemTopics) {
    name: '${t.topicName}-Deploy'
    scope: resourceGroup(sourceObjectResourceGroup)
    params: {
      name: t.topicName
      source: resourceId(sourceObjectResourceGroup,'Microsoft.Storage/storageAccounts', t.sourceObject)
      topicType: 'Microsoft.Storage.StorageAccounts'
    }
  }
]

module SystemTopicSubscriptions 'ts/modules:ms.resourceconnector.eventgrid.systemtopic.eventsubscription:0.6' = [
  for sub in systemTopicSubscriptions: if (deploySystemTopics) {
    name: '${sub.name}-Deploy'
    dependsOn: SystemTopic
    scope: resourceGroup(sourceObjectResourceGroup)
    params: {
      name: sub.name
      systemTopicName: sub.topicName
      destination: {
        endpointType: 'AzureFunction'
        properties: {
          resourceId: '${resourceId(destinationObjectResourceGroup,'Microsoft.Web/sites',sub.destinationObject)}/functions/${sub.destinationFunction}'
          maxEventsPerBatch: 1
          preferredBatchSizeInKilobytes: 64
        }
      }
      filter: {
        includedEventTypes: sub.filterConfig.eventTypes
        subjectBeginsWith: sub.filterConfig.subjectBeginsWith
        enableAdvancedFilteringOnArrays: true
      }
      eventDeliverySchema: 'EventGridSchema'
      retryPolicy: {
        maxDeliveryAttempts: 30
        eventTimeToLiveInMinutes: 1440
      }
      deadLetterDestination: {
        endpointType: 'StorageBlob'
        properties: {
          resourceId: resourceId(
            sourceObjectResourceGroup,
            'Microsoft.Storage/storageAccounts',
            sub.sourceObject
          )
          blobContainerName: sub.dlqContainerName
        }
      }
    }
  }
]

module Topic 'ts/modules:ms.resourceconnector.eventgrid.topic:0.6' = [
  for t in topicSubscriptions: if (deployCustomTopics) {
    name: '${t.topicName}-Deploy'
    params: {
      name: t.topicName
    }
  }
]
module TopicSubscriptions 'ts/modules:ms.resourceconnector.eventgrid.topic.eventsubscription:0.6' = [
  for sub in topicSubscriptions: if (deployCustomTopics) {
    name: '${sub.name}-subs-Deploy'
    dependsOn: Topic
    params: {
      name: sub.name
      topicName: sub.topicName
      destination: {
        endpointType: sub.endpointType
        properties: {
          resourceId: sub.endpointType == 'AzureFunction'
            ? '${resourceId('Microsoft.Web/sites',sub.triggerParentResourceName)}/functions/${sub.triggerResourceName}'
            : resourceId(
                sub.triggerResourceGroupName,
                'Microsoft.ServiceBus/namespaces/topics',
                sub.triggerParentResourceName,
                sub.triggerResourceName
              )
          maxEventsPerBatch: 1
          preferredBatchSizeInKilobytes: 64
        }
      }
      // filter: {
      //   includedEventTypes: sub.filterConfig.eventTypes
      //   advancedFilters: sub.filterConfig.EventGridAdvancedFiltersValue
      //   enableAdvancedFilteringOnArrays: true
      // }
      eventDeliverySchema: 'EventGridSchema'
      retryPolicy: {
        maxDeliveryAttempts: 30
        eventTimeToLiveInMinutes: 1440
      }
      labels: []
    }
  }
]
