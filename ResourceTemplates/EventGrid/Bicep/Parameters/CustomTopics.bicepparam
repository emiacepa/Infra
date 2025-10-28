using './../EventGrid.bicep'


param deployCustomTopics = true

param systemTopicSubscriptions = []

param topicSubscriptions = [
  {
    topicName: readEnvironmentVariable('eventGridTopicName', '__null__') 
    name: readEnvironmentVariable('eventGridSubscriptionName', '__null__')
    triggerResourceName: readEnvironmentVariable('eventGridTriggerResourceName', '__null__')
    triggerResourceGroupName: readEnvironmentVariable('eventGridTriggerResourceGroupName', '__null__')
    triggerParentResourceName: readEnvironmentVariable('eventGridTriggerFatherResourceName', '__null__')
    endpointType: readEnvironmentVariable('EventGridEndpointType', '__null__')    
    filterConfig: {
      eventTypes: [
        readEnvironmentVariable('EventGridEventTypeFilter', '__null__')
      ]
      EventGridAdvancedFiltersValue: [
        {
          values: ['fileupload']
          operatorType: 'StringContains'
          key: 'subject'
        }
      ]
    }
  }
]
