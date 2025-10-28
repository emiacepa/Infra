using './../StorageAccountShare.bicep'

param azureStorageName = readEnvironmentVariable('azureStorageName', '__null__')

param fileShares = [
  {
    name: readEnvironmentVariable('fileShareName', '__null__')
    shareQuota: int(readEnvironmentVariable('fileShareQuota', '0'))
    accessTier: readEnvironmentVariable('fileShareAccessTier', '__null__')
    enabledProtocols: readEnvironmentVariable('fileShareEnabledProtocols', '__null__')
  }
]
