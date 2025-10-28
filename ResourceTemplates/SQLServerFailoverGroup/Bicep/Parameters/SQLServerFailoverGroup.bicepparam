using '../SQLServerFailoverGroup.bicep'

param failoverGroupConfig = [
  {
    failoverGroupName: readEnvironmentVariable('failoverGroupName', '__null__')
    primaryServer: {
      name: readEnvironmentVariable('sqlServerName', '__null__')
      resourceGroup: readEnvironmentVariable('dbResourceGroupName', '__null__')
    }
    secondaryServer: {
      name: readEnvironmentVariable('sqlServerReplicationName', '__null__')
      resourceGroup: readEnvironmentVariable('replicationResourceGroupName', '__null__')
    }
    readWriteEndpoint: {
      failoverPolicy: 'Automatic'
      failoverWithDataLossGracePeriodMinutes: 60
    }
    readOnlyEndpoint: {
      failoverPolicy: 'Disabled'
    }
    databases: []
  }
]
