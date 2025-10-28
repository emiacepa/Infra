param insightComponents array
param dbActionGroups array
param actionGroups array
param metricAlerts array
param kvResourceGroupName string = resourceGroup().name

module insightComponent 'ts/modules:ms.insights.components:0.4.1.0' = [
  for ic in insightComponents: {
    name: '${ic.name}-Deploy'
    params: {
      name: ic.name
      workspaceResourceId: resourceId(
        subscription().subscriptionId,
        resourceGroup().name,
        'Microsoft.OperationalInsights/workspaces',
        ic.workspaceResourceName
      )
    }
  }
]

module actionGroup 'ts/modules:ms.insights.actiongroups:0.4.0' = [
  for ag in actionGroups: {
    name: '${ag.name}-deploy'
    dependsOn: [insightComponent]
    params: {
      // Required parameters
      groupShortName: '${ag.shortName}'
      name: '${ag.name}'
      // Non-required parameters
      emailReceivers: [
        {
          emailAddress: '${ag.emailAddress}'
          name: '${ag.emailName}'
          useCommonAlertSchema: true
        }
      ]
      roleAssignments: []
      smsReceivers: []
      tags: resourceGroup().tags
    }
  }
]

//Action Groups and Alert Rules
module dbActionGroup 'ts/modules:ms.insights.actiongroups:0.4.0' = [
  for dbActionGroup in dbActionGroups: {
    name: '${dbActionGroup.actionGroupName}-ActionGroup-Deploy'
    dependsOn: [insightComponent]
    params: {
      name: dbActionGroup.actionGroupName
      groupShortName: dbActionGroup.shortActionGroupName
      enabled: true
      emailReceivers: dbActionGroup.databaseSupportEmail
    }
  }
]

module metricAlert 'ts/modules:ms.insights.metricalerts:0.4.0' = [
  for ma in metricAlerts: {
    name: '${ma.name}-Deploy'
    dependsOn: [actionGroup]
    params: {
      scopes: [
        resourceId(
          ma.ResourceGroupName,
          'Microsoft.Insights/Components',
          ma.appInsightName
        )
      ]
      criterias: [
        {
          criterionType: 'staticThresholdCriterion'
          metricName: 'exceptions/count'
          metricNamespace: 'Microsoft.Insights/Components'
          name: 'Server Exceptions'
          operator: 'GreaterThan'
          threshold: '${ma.serverExceptionThreshold}'
          timeAggregation: 'Count'
          dimensions: [
            {
              name: 'cloud/roleName'
              operator: 'Include'
              values: ['*']
            }
            {
              name: 'client/type'
              operator: 'Include'
              values: ['*']
            }
          ]
        }
      ]
      evaluationFrequency: 'PT5M'
      windowSize: 'PT5M'
      severity: 3
      enabled: true
      actions: [
        {
          actionGroupId: resourceId(
            ma.ResourceGroupName,
            'microsoft.insights/actionGroups',
            ma.actionGroupName
          )
        }
      ]
      name: '${ma.appInsightName} - Exceptions'
    }
  }
]

module keyVaultSecretInstrumentation 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for ic in insightComponents: {
    name: '${ic.secretName}-Secret'
    scope: resourceGroup(kvResourceGroupName) 
    dependsOn: [
      insightComponent[indexOf(insightComponents, ic)]
    ]
    params: {
      keyVaultName: '${ic.keyvaultName}'
      name: '${ic.secretName}'
      value: insightComponent[indexOf(insightComponents, ic)].outputs.instrumentationKey
    }
  }
]

module keyVaultSecretConnectionString 'ts/modules:ms.resourceconnector.keyvault.vault.secret:0.11.0' = [
  for ic in insightComponents: {
    name: '${ic.connectionStringSecretName}-Secret'
    scope: resourceGroup(kvResourceGroupName) 
    dependsOn: [
      insightComponent[indexOf(insightComponents, ic)]
    ]
    params: {
      keyVaultName: '${ic.keyvaultName}'
      name: '${ic.secretName}'
      value: insightComponent[indexOf(insightComponents, ic)].outputs.connectionString
    }
  }
]
