using './../AppInsights.bicep'

param kvResourceGroupName = readEnvironmentVariable('resourceGroupName', '__null__')

param insightComponents = [
  {
    name: readEnvironmentVariable('AppInsightsNameSecondary', '__null__')
    workspaceResourceName: readEnvironmentVariable('SecondarylogAnalyticsWorkspaceName', '__null__')
    secretName: '${readEnvironmentVariable('InsightsKeySecretName', '__null__')}Secondary'
    connectionStringSecretName: 'ApplicationInsightsConnectionStringSecondary'
    keyvaultName: readEnvironmentVariable('KeyvaultName', '__null__')
  }
]

param actionGroups = [
  {
    name: readEnvironmentVariable('actionGroupNameSecondary', '__null__')
    appInsightName: readEnvironmentVariable('AppInsightsNameSecondary', '__null__')
    workspaceResourceName: readEnvironmentVariable('SecondarylogAnalyticsWorkspaceName', '__null__')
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
    appInsightName: readEnvironmentVariable('AppInsightsNameSecondary', '__null__')
    workspaceResourceName: readEnvironmentVariable('SecondarylogAnalyticsWorkspaceName', '__null__')
    serverExceptionThreshold: int(readEnvironmentVariable('envServerExceptionThreshold', '0'))
    actionGroupName: readEnvironmentVariable('actionGroupNameSecondary', '__null__')
    ResourceGroupName: readEnvironmentVariable('SECONDARYRESOURCEGROUPNAME', '__null__')

  }
]
