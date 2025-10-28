param storageAccountName string
param eventGridTopicResourceGroup string
param eventGridTopicName string
param malwareScanningCapGBPerMonth int

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}


resource defenderForStorageSettings 'Microsoft.Security/DefenderForStorageSettings@2024-10-01-preview' = {
  name: 'current'
  scope: storageAccount
  properties: {
   isEnabled: true
   malwareScanning: {
     onUpload: {
       isEnabled: true
       capGBPerMonth: malwareScanningCapGBPerMonth
     }
     scanResultsEventGridTopicResourceId: resourceId(eventGridTopicResourceGroup, 'Microsoft.EventGrid/topics', eventGridTopicName)
    }
   sensitiveDataDiscovery: {
     isEnabled: true
   }
   overrideSubscriptionLevelSettings: true
  }
 }
