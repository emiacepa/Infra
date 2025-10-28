param cosmosDBs array
param kvResourceGroupName string = resourceGroup().name

var props = [
  {
    computedProperty: cosmosDBs[0].databaseName == 'tasks'
      ? [
          {
            name: 'cp_orderStatus'
            query: 'SELECT VALUE LOWER(c[\'orderItem\'][\'statusText\']) ?? LOWER(c[\'order\'][\'statusText\']) FROM c'
          }
          {
            name: 'cp_reference'
            query: 'SELECT VALUE LOWER(StringToNull(c[\'orderItem\'][\'reference\'])) ?? LOWER(c[\'order\'][\'reference\']) FROM c'
          }
          {
            name: 'cp_workflowTaskId'
            query: 'SELECT VALUE c[\'taskInstanceTypeEnum\'] = 2 ? c[\'filteredGroupId\'] : c[\'workflowTask\'][\'taskTypeId\'] FROM c'
          }
          {
            name: 'cp_orderReference'
            query: 'SELECT VALUE LOWER(c[\'order\'][\'reference\']) FROM c'
          }
          {
            name: 'cp_orderPartner'
            query: 'SELECT VALUE LOWER(c[\'order\'][\'partner\'][\'companyName\']) FROM c'
          }
          {
            name: 'cp_customerName'
            query: 'SELECT VALUE LOWER(c[\'order\'][\'customer\'][\'customerName\']) FROM c'
          }
        ]
      : (cosmosDBs[0].databaseName == 'timeline' ? [] : [])
    excludedPaths: cosmosDBs[0].databaseName == 'tasks'
      ? [
          {
            path: '/"_etag"/?'
          }
          {
            path: '/*'
          }
        ]
      : (cosmosDBs[0].databaseName == 'AccessLog'
          ? [
              {
                path: '/"_etag"/?'
              }
            ]
          : [
              {
                path: '/*'
              }
              {
                path: '/_etag/?'
              }
            ])
    capability: cosmosDBs[0].databaseName == 'eventlog'
      ? [
          {
            name: 'EnableServerless'
          }
        ]
      : []
    containerName: cosmosDBs[0].containerName
    backupPolicy: cosmosDBs[0].backupPolicy == 'Periodic'
      ? {
          type: 'Periodic'
          periodicModeProperties: {
            backupIntervalInMinutes: 240
            backupRetentionIntervalInHours: 8
            backupStorageRedundancy: cosmosDBs[0].backupStorageRedundancy
          }
        }
      : (cosmosDBs[0].backupPolicy == 'Continuous'
          ? {
              type: 'Continuous'
              continuousModeProperties: {
                tier: 'Continuous7Days'
              }
            }
          : {
              type: 'Periodic'
              periodicModeProperties: {
                backupIntervalInMinutes: 240
                backupRetentionIntervalInHours: 8
                backupStorageRedundancy: cosmosDBs[0].backupStorageRedundancy
              }
            })
  }
]
// serverless is eventlog
var isServerlessEnabled = contains(
  props[0].capability,
  { name: 'EnableServerless' }
)
var isAccessLog = cosmosDBs[0].databaseName == 'AccessLog' ? true : false

var partitionKeyKind = cosmosDBs[0].databaseName == 'suppliers'
  ? 'MultiHash'
  : 'Hash'

var enableFreeTier = cosmosDBs[0].databaseName == 'timeline' && contains(
    cosmosDBs[0].accountName,
    '-dev-'
  )
  ? true
  : false

resource databaseAccount 'Microsoft.DocumentDB/databaseAccounts@2024-11-15' = [
  for dbs in cosmosDBs: {
    name: dbs.accountName
    location: dbs.resourcelocation
    kind: 'GlobalDocumentDB'
    identity: {
      type: 'None'
    }
    properties: {
      publicNetworkAccess: 'Enabled'
      enableAutomaticFailover: false
      enableMultipleWriteLocations: false
      isVirtualNetworkFilterEnabled: false
      virtualNetworkRules: []
      disableKeyBasedMetadataWriteAccess: false
      enableFreeTier: enableFreeTier
      enableAnalyticalStorage: false
      analyticalStorageConfiguration: {
        schemaType: 'WellDefined'
      }
      databaseAccountOfferType: 'Standard'
      defaultIdentity: 'FirstPartyIdentity'
      networkAclBypass: 'None'
      disableLocalAuth: false
      enablePartitionMerge: false
      enableBurstCapacity: false
      minimalTlsVersion: 'Tls12'
      consistencyPolicy: {
        defaultConsistencyLevel: 'Session'
        maxIntervalInSeconds: 5
        maxStalenessPrefix: 100
      }
      locations: dbs.resourcelocations
      //dbs.resourcelocation
      cors: []
      capabilities: props[0].capability
      ipRules: []
      backupPolicy: props[0].backupPolicy
      networkAclBypassResourceIds: []
      capacity: isServerlessEnabled
        ? null
        : {
            totalThroughputLimit: dbs.totalThroughputLimit
          }
    }
  }
]

module sqlDatabase 'ts/modules:ms.resourceconnector.documentdb.databaseaccount.sqldatabase:0.4.2220' = [
  for db in cosmosDBs: {
    name: '${db.databaseName}-deploy'
    params: {
      name: db.databaseName
      databaseAccountName: db.accountName
      autoscaleSettingsMaxThroughput: isServerlessEnabled
        ? null
        : db.dbMaxThroughput
      throughput: isServerlessEnabled ? null : db.dbThroughput
    }
    dependsOn: [
      databaseAccount
    ]
  }
]

resource sqlContainerAccessLog 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2024-05-15' = if (isAccessLog) {
  name: '${cosmosDBs[0].accountName}/${cosmosDBs[0].databaseName}/${cosmosDBs[0].ContainerName}'
  properties: {
    resource: {
      id: cosmosDBs[0].containerName
      indexingPolicy: {
        automatic: true
        indexingMode: 'consistent'
        includedPaths: [
          {
            path: '/*'
          }
        ]
        excludedPaths: [
          {
            path: '/"_etag"/?'
          }
        ]
      }
      partitionKey: {
        paths: [
          '/userId'
        ]
        kind: 'Hash'
        version: 2
      }
      defaultTtl: 600
      uniqueKeyPolicy: {
        uniqueKeys: []
      }
      conflictResolutionPolicy: {
        mode: 'LastWriterWins'
        conflictResolutionPath: '/_ts'
      }
      computedProperties: []
    }
  }
  dependsOn: [
    databaseAccount
    sqlDatabase
  ]
}

module sqlContainer 'ts/modules:ms.resourceconnector.documentdb.databaseaccount.sqldatabase.container:0.4.2220' = if (!isAccessLog) {
  name: '${cosmosDBs[0].containerName}-mod-deploy'
  params: {
    name: cosmosDBs[0].containerName
    databaseAccountName: cosmosDBs[0].accountName
    sqlDatabaseName: cosmosDBs[0].databaseName
    throughput: isServerlessEnabled ? null : cosmosDBs[0].throughput
    autoscaleSettingsMaxThroughput: isServerlessEnabled
      ? null
      : cosmosDBs[0].maxThroughput
    kind: partitionKeyKind
    //          partitionKeyPath: cosmosDBs[0].partitionKeyPath
    paths: cosmosDBs[0].partitionKeyPath
    indexingPolicy: {
      automatic: true
      indexingMode: 'consistent'
      includedPaths: cosmosDBs[0].includedPaths
      excludedPaths: props[0].excludedPaths
      compositeIndexes: cosmosDBs[0].compositeIndexes
    }
    conflictResolutionPolicy: {
      mode: 'LastWriterWins'
      conflictResolutionPath: '/_ts'
    }
    computedProperty: props[0].computedProperty
  }
  dependsOn: [
    databaseAccount
    sqlDatabase
  ]
}

resource databaseContainerUserFunc 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers/userDefinedFunctions@2024-05-15' = if (isServerlessEnabled) {
  #disable-next-line use-parent-property
  name: '${cosmosDBs[0].accountName}/${cosmosDBs[0].databaseName}/${cosmosDBs[0].ContainerName}/formatDate'
  properties: {
    resource: {
      id: 'formatDate'
      body: 'function formatDate(dateString) {\r\n    var date = new Date(dateString);\r\n    var formattedDate = date.toISOString();\r\n    return formattedDate;\r\n}'
    }
  }
  dependsOn: [
    sqlContainer
  ]
}

module databaseAccountSecretConn 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for dbz in cosmosDBs: {
    name: 'dbSecret-${dbz.SecretName}'
    scope: resourceGroup(kvResourceGroupName)
    dependsOn: [
      databaseAccount[indexOf(cosmosDBs, dbz)]
    ]
    params: {
      keyVaultName: '${dbz.keyVaultName}'
      name: '${dbz.secretName}'
      value: databaseAccount[indexOf(cosmosDBs, dbz)].listConnectionStrings().connectionStrings[0].connectionString
    }
  }
]

module databaseAccountSecretKey 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for dbz in cosmosDBs: {
    name: 'dbSecret-${dbz.KeySecretName}'
    scope: resourceGroup(kvResourceGroupName)
    dependsOn: [
      databaseAccount[indexOf(cosmosDBs, dbz)]
    ]
    params: {
      keyVaultName: '${dbz.keyVaultName}'
      name: '${dbz.KeySecretName}'
      value: databaseAccount[indexOf(cosmosDBs, dbz)].listKeys().primaryMasterKey
    }
  }
]
