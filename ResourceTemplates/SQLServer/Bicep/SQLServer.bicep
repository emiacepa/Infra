param sqlServers array
param location string = resourceGroup().location
param administratorLogin string
@secure()
param administratorLoginPassword string

module sqlServer 'ts/modules:ms.resourceconnector.sql.server:0.20' = [
  for server in sqlServers: {
    name: '${server.name}-Deploy'
    params: {
      name: server.name
      location: location
      administratorLogin: administratorLogin
      administratorLoginPassword: administratorLoginPassword
      minimalTlsVersion: '1.2'
      firewallRules: [
        for rule in server.firewallRules.rules: {
          name: rule.name
          startIpAddress: rule.startIp
          endIpAddress: rule.endIp
        }
      ]
      auditSettings: server.enableAuditing == true
        ? {
            state: 'Enabled'
            storageAccountResourceId: resourceId(
              'Microsoft.Storage/storageAccounts',
              server.auditBlobStorageName
            )
            retentionDays: 365
            auditActionsAndGroups: [
              'USER_CHANGE_PASSWORD_GROUP'
              'FAILED_DATABASE_AUTHENTICATION_GROUP'
              'SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP'
              'SCHEMA_OBJECT_CHANGE_GROUP'
            ]
            isStorageSecondaryKeyInUse: false
          }
        : {}
    }
  }
]

resource sqlServerParent 'Microsoft.Sql/servers@2023-08-01' existing = {
  name: '${sqlServers[0].name}'
  dependsOn: [
    sqlServer[0]
  ]
}


module alertRules 'ts/modules:ms.insights.scheduledqueryrules:0.4.0' = [
  for server in sqlServers: {
    name: '${server.name}-Alert-Deploy'
    dependsOn: [
      sqlServerParent
    ]
    params: {
      name: '${server.name} - Database Inaccessible'
      location: location
      alertDescription: 'SQL databases are being made inaccessible'
      severity: 0
      evaluationFrequency: 'PT1M'
      windowSize: 'PT15M'
      scopes: [
        resourceId('Microsoft.Sql/servers', sqlServers[0].name)
      ]
      criterias: {
        allOf: [
          {
            query: 'AzureActivity\n| where CategoryValue == "Administrative"\n    and Properties_d.EventName == "MakeDatabaseInaccessible"\n    and ActivityStatusValue == "Started"\n| sort by TimeGenerated desc '
            timeAggregation: 'Count'
            operator: 'GreaterThanOrEqual'
            threshold: 1
            failingPeriods: {
              numberOfEvaluationPeriods: 1
              minFailingPeriodsToAlert: 1
            }
          }
        ]
      }
      autoMitigate: true
      actions: [
        resourceId(
          'Microsoft.Insights/actionGroups',
          sqlServers[0].actionGroupName
        )
      ]
    }
  }
]

resource connectionPolicy 'Microsoft.Sql/servers/connectionPolicies@2024-05-01-preview' = {
  parent: sqlServerParent
  name: 'default'
  properties: {
    connectionType: sqlServers[0].sqlConnectionPoliciesType
  }
}
