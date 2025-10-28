using './../EventGrid.bicep'

param destinationObjectResourceGroup = readEnvironmentVariable('eventGridDestinationObjectResourceGroup', '__null__') //'WEU-DEV01-RGP-APPGGEVL01'//
param sourceObjectResourceGroup = readEnvironmentVariable('eventGridSourceObjectResourceGroup', '__null__')
param deploySystemTopics = true

param systemTopicSubscriptions = [
  {
    topicName: readEnvironmentVariable('eventGridTopicName', '__null__')    //ig-readEnvironmentVariable('region', '__null__')-readEnvironmentVariable('environmentName', '__null__')-eventlogger-eventgrid-topic    
    name: readEnvironmentVariable('eventGridSubscriptionName', '__null__')
    subscriptionName: readEnvironmentVariable('eventGridSubscriptionName', '__null__') //ig-readEnvironmentVariable('region', '__null__')-readEnvironmentVariable('environmentName', '__null__')-eventlog-sendgrid
    endpointType: 'AzureFunction'
    destinationFunction: readEnvironmentVariable('eventGridDestinationFunction', '__null__') //EventLogIndexer
    destinationObject: readEnvironmentVariable('eventGridDestinationObject', '__null__') //ig-weu-prd-eventlog-functions
     //ig-weu-prd-eventlog-functions
    sourceObject: readEnvironmentVariable('eventGridSourceObject', '__null__') //igweudevgggen01
    filterConfig: {
      eventTypes: [
        readEnvironmentVariable('eventGridFilterType', '__null__') //"Microsoft.Storage.BlobCreated"
      ]
      subjectBeginsWith: readEnvironmentVariable('eventGridFilterSubject', '__null__') ///blobServices/default/containers/eventlog/
    }
    dlqContainerName: 'dlq'
  }
]

param topicSubscriptions = []
