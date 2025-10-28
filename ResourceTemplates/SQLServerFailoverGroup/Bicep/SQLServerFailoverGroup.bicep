param failoverGroupConfig array

// Reference to primary server
resource primaryServer 'Microsoft.Sql/servers@2021-11-01' existing = {
  name: failoverGroupConfig[0].primaryServer.name
  scope: resourceGroup(failoverGroupConfig[0].primaryServer.resourceGroup)
}

// Reference to secondary server
resource secondaryServer 'Microsoft.Sql/servers@2021-11-01' existing = {
  name: failoverGroupConfig[0].secondaryServer.name
  scope: resourceGroup(failoverGroupConfig[0].secondaryServer.resourceGroup)
}

// Create failover group
resource failoverGroup 'Microsoft.Sql/servers/failoverGroups@2021-11-01' = {
  name: '${primaryServer.name}/${failoverGroupConfig[0].failoverGroupName}'
  properties: {
    serverName: primaryServer.name
    partnerServers: [
      {
        id: secondaryServer.id
      }
    ]
    readWriteEndpoint: failoverGroupConfig[0].readWriteEndpoint
    readOnlyEndpoint: failoverGroupConfig[0].readOnlyEndpoint
    databases: failoverGroupConfig[0].databases
  }
}
