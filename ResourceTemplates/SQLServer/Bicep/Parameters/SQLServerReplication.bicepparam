using '../SQLServer.bicep'

param administratorLogin = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  readEnvironmentVariable('SqlAdminUserNameSecretName', '__null__')
)
param administratorLoginPassword = az.getSecret(
  readEnvironmentVariable('subscriptionId', '__null__'),
  readEnvironmentVariable('resourceGroupName', '__null__'),
  readEnvironmentVariable('KeyvaultName', '__null__'),
  readEnvironmentVariable('SqlAdminPasswordSecretName', '__null__')
)

param location = readEnvironmentVariable('replicationAzureLocation', '__null__')

param sqlServers = [
  {
    name: readEnvironmentVariable('sqlServerReplicationName', '__null__')
    keyVault: readEnvironmentVariable('SecondarySqlReportingAdminPasswordSecretName', '__null__')
    enableAuditing: readEnvironmentVariable('envSQLServerAuditings', '__null__')
    auditBlobStorageName: readEnvironmentVariable('AzureStorageNameSecondary', '__null__')
    adAdminGroupName: readEnvironmentVariable('dbADAdminGroupName', '__null__')
    adAdminGroupSID: readEnvironmentVariable('dbADAdminGroupSID', '__null__')
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
    shortActionGroupName: readEnvironmentVariable('shortDbActionGroupName', '__null__')
    databaseSupportEmail: json(readEnvironmentVariable('databaseSupportEmail', '[]'))
    sqlConnectionPoliciesType: readEnvironmentVariable('sqlConnectionPoliciesType', '__null__')
    firewallRules: json(readEnvironmentVariable('sqlServerFirewallRules', '[]'))
  }
]
