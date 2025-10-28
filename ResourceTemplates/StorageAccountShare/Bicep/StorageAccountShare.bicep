param azureStorageName string
param fileShares array

resource fileShare 'Microsoft.Storage/storageAccounts/fileServices/shares@2024-01-01' = [
  for share in fileShares: {
    name: '${azureStorageName}/default/${share.name}'
    properties: {
      accessTier: share.?accessTier ?? 'TransactionOptimized'
      shareQuota: share.shareQuota
      enabledProtocols: share.?enabledProtocols ?? 'SMB'
    }
  }
]
