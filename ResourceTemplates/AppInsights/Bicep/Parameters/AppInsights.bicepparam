using './../AppInsights.bicep'


param insightComponents = [
  {
    name: readEnvironmentVariable('AppInsightsName', '__null__')
    workspaceResourceName: readEnvironmentVariable('logAnalyticsWorkspaceName', '__null__')
    secretName: readEnvironmentVariable('InsightsKeySecretName', '__null__')
    connectionStringSecretName: 'ApplicationInsightsConnectionString'
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')    

  }
]

param actionGroups = [
  {
    name: readEnvironmentVariable('actionGroupName', '__null__')
    appInsightName: readEnvironmentVariable('AppInsightsName', '__null__')
    workspaceResourceName: readEnvironmentVariable('logAnalyticsWorkspaceName', '__null__')
    shortName: readEnvironmentVariable('shortActionGroupName', '__null__')
    emailAddress: readEnvironmentVariable('stdactionGroupEmail', '__null__')
    emailName: readEnvironmentVariable('stdactionGroupEmailName', '__null__')
  }
]

param dbActionGroups = [
  {
    actionGroupName: readEnvironmentVariable('dbActionGroupName', '__null__')
    shortActionGroupName: readEnvironmentVariable('shortDbActionGroupName', '__null__')
    databaseSupportEmail: json(readEnvironmentVariable('databaseSupportEmail', '[]'))
  }
]


param metricAlerts = [
  {
    name: 'Exceptions'
    appInsightName: readEnvironmentVariable('AppInsightsName', '__null__')
    workspaceResourceName: readEnvironmentVariable('logAnalyticsWorkspaceName', '__null__')
    serverExceptionThreshold: int(readEnvironmentVariable('envServerExceptionThreshold', '0'))
    actionGroupName: readEnvironmentVariable('actionGroupName', '__null__')
    ResourceGroupName: readEnvironmentVariable('RESOURCEGROUPNAME', '__null__')

  }
]
