param batchAccounts array
param batchPools array
param location string = resourceGroup().location

resource batchAccount 'Microsoft.Batch/batchAccounts@2024-07-01' = [
  for ba in batchAccounts: {
    name: ba.name
    location: location
    identity: {
      type: 'SystemAssigned'
    }
    properties: {
      poolAllocationMode: 'UserSubscription'
      keyVaultReference: {
        id: resourceId('Microsoft.KeyVault/vaults', ba.keyvaultName)
        url: 'https://${ba.keyvaultName}.vault.azure.net/'
      }
      publicNetworkAccess: 'Enabled'
      encryption: {
        keySource: 'Microsoft.Batch'
      }
      allowedAuthenticationModes: [
        'AAD'
        'TaskAuthenticationToken'
      ]
    }
  }
]

resource batchPool 'Microsoft.Batch/batchAccounts/pools@2023-05-01' = [
  for pool in batchPools: {
    name: '${batchAccounts[0].name}/${batchAccounts[0].name}-${pool.name}'
    dependsOn: [
      batchAccount
    ]
    properties: {
      vmSize: pool.size
      interNodeCommunication: 'Disabled'
      taskSlotsPerNode: 1
      taskSchedulingPolicy: {
        nodeFillType: 'Pack'
      }
      deploymentConfiguration: {
        virtualMachineConfiguration: {
          imageReference: {
            publisher: 'microsoftwindowsserver'
            offer: 'windowsserver'
            sku: '2019-datacenter-core-smalldisk'
            version: 'latest'
          }
          nodeAgentSkuId: 'batch.node.windows amd64'
          windowsConfiguration: {
            enableAutomaticUpdates: false
          }
          nodePlacementConfiguration: {
            policy: 'Regional'
          }
        }
      }
      networkConfiguration: {
        publicIPAddressConfiguration: {
          provision: 'BatchManaged'
        }
      }
      scaleSettings: {
        fixedScale: {
          targetDedicatedNodes: 0
          targetLowPriorityNodes: 1
          resizeTimeout: 'PT15M'
        }
      }
    }
  }
]
