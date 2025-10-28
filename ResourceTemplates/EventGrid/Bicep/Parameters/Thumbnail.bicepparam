using './../EventGrid.bicep'


param deploySystemTopics = bool(readEnvironmentVariable('AddThumbnailEventGrid', 'false'))

param systemTopicSubscriptions = [
  {
    topicName: readEnvironmentVariable('EgTopic', '__null__')
    name: readEnvironmentVariable('EgThuSubscription', '__null__') //
    subscriptionName: readEnvironmentVariable('EgThuSubscription', '__null__')
    endpointType: 'AzureFunction'
    destinationFunction: 'ResizeImageTrigger'
    destinationObject: readEnvironmentVariable('EgThuDestinationObject', '__null__')
    sourceObject: readEnvironmentVariable('EgThuSourceObject', '__null__')
    filterConfig: {
      eventTypes: [
        readEnvironmentVariable('EgThuEventTypes', '__null__')
      ]
      subjectBeginsWith: '/blobServices/default/containers/fileupload/'
    }
    dlqContainerName: 'dlq'
  }
]

param topicSubscriptions = []
