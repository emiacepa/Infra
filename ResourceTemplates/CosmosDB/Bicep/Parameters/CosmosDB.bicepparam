using './../CosmosDB.bicep'

var throughputVal = readEnvironmentVariable('envThroughputValue', 'null')
var maxThroughputVal = readEnvironmentVariable('envThroughputMaxValue', 'null')
var dbThroughputVal = readEnvironmentVariable('envDBThroughputValue', 'null')
var dbMaxThroughputVal = readEnvironmentVariable('envDBThroughputMaxValue', 'null')
var totalThroughputLimitVal = readEnvironmentVariable('envThroughputTotalLimit', 'null')

param cosmosDBs = [
  {
    accountName: readEnvironmentVariable('CosmosAccountName', '__null__')
    databaseName: readEnvironmentVariable('CosmosDBName', '__null__')
    containerName: readEnvironmentVariable('CosmosContainerName', '__null__')
    resourcelocation: readEnvironmentVariable('CosmosDBLocation', '__null__')
    resourcelocations: json(readEnvironmentVariable('envCosmosDBLocations', '[]'))
    backupPolicy: readEnvironmentVariable('CosmosBackupPolicy', '__null__') //'Periodic' , 'Continuous'
    backupStorageRedundancy: readEnvironmentVariable('envCosmosRedundancy', '__null__') //'Local' , 'Geo'
    throughput: throughputVal == 'null' ? null : int(throughputVal)
    maxThroughput: maxThroughputVal == 'null' ? null : int(maxThroughputVal)
    dbThroughput: dbThroughputVal == 'null' ? null : int(dbThroughputVal)
    dbMaxThroughput: dbMaxThroughputVal == 'null' ? null : int(dbMaxThroughputVal)
    totalThroughputLimit: totalThroughputLimitVal == 'null' ? null : int(totalThroughputLimitVal)
    partitionKeyPath: json(readEnvironmentVariable('partitionKeyPath', '[]'))
    includedPaths: json(readEnvironmentVariable('indexingPolicyIncludedPaths', '[]'))
    compositeIndexes: json(readEnvironmentVariable('indexingPolicyCompositeIndexes', '[]'))
    keyVaultName: readEnvironmentVariable('KeyVaultName', '__null__')
    SecretName: readEnvironmentVariable('secretNameConnectionString', '__null__')
    KeySecretName: readEnvironmentVariable('secretNameCosmosKey', '__null__')
  }
]

    // throughput: any(readEnvironmentVariable('envThroughputValue', '0'))
    // maxThroughput: any(readEnvironmentVariable('envThroughputMaxValue', '0'))
    // dbThroughput: any(readEnvironmentVariable('envDBThroughputValue', '0'))
    // dbMaxThroughput: any(readEnvironmentVariable('envDBThroughputMaxValue', '0'))
    // totalThroughputLimit: any(readEnvironmentVariable('envThroughputTotalLimit', '0'))
