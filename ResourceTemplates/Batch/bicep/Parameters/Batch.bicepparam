using '../Batch.bicep'


param batchAccounts = [
  {
    name: readEnvironmentVariable('BatchAccountName', '__null__')
    batchPools: readEnvironmentVariable('BatchAccountPools', '__null__')
    keyVaultName: readEnvironmentVariable('KeyvaultName', '__null__')
  }
]

param batchPools = [
  {
    name: 'batchPool'
    size: 'STANDARD_A2_V2'    
  }
]
