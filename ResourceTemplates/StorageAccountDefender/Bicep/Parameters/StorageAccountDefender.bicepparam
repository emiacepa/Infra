using './../StorageAccountDefender.bicep'

param storageAccountName = readEnvironmentVariable('azureStorageName', '__null__')

param eventGridTopicResourceGroup = readEnvironmentVariable('stdVirusScanListenerEventGridTopicRG', '__null__')

param eventGridTopicName = readEnvironmentVariable('stdVirusScanListenerEventGridTopicName', '__null__')

param malwareScanningCapGBPerMonth = int(readEnvironmentVariable('envStorageAccountMalwareScanningCapGBPerMonth', '0'))
