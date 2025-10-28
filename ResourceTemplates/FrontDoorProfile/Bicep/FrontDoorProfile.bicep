param frontDoorProfileName string
param roleAssignments array
param secrets array
param frontDoorWebApplicationFirewallPolicies array


module frontDoorProfile 'ts/modules:ms.resourceconnector.cdn.profile:0' = {
  name: '${frontDoorProfileName}-profileDeploy'
  params: {
    name: frontDoorProfileName
    sku: 'Premium_AzureFrontDoor'
    location: 'global'
  }
}

resource frontDoor 'Microsoft.Cdn/profiles@2024-09-01' existing = {
  name: frontDoorProfileName
  dependsOn: [frontDoorProfile]
}

// Built-in role definition ID for CDN Contributor
var cdnContributorRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  'ec156ff8-a8d1-4d15-830c-5b80698ca432'
)
// Built-in role definition ID for CDN Contributor
var cdnEndpointContributorRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '426e0c7f-0c7e-4658-b36f-ff54d6c29b45'
)

// // Assign the CDN Contributor role to the specified principals
resource cdnContributorRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [
  for role in roleAssignments: {
    name: guid(
      subscription().id,
      resourceGroup().id,
      'cdn-contributor-role-assignment',
      frontDoorProfileName,
      role.objectId
    )
    scope: frontDoor // Assign role at the Front Door profile level
    properties: {
      roleDefinitionId: cdnContributorRoleDefinitionId
      principalId: role.objectId
      principalType: 'ServicePrincipal'
    }
  }
]// // Assign the CDN Endpoint Contributor role to the specified principals
resource cdnEndpointContributorRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [
  for role in roleAssignments: {
    name: guid(
      subscription().id,
      resourceGroup().id,
      'cdn-endpoint-contributor-role-assignment',
      frontDoorProfileName,
      role.objectId
    )
    scope: frontDoor // Assign role at the Front Door profile level
    properties: {
      roleDefinitionId: cdnEndpointContributorRoleDefinitionId
      principalId: role.objectId
      principalType: 'ServicePrincipal'
    }
  }
]

module azureFrontDoorProfileSecrets 'ts/modules:ms.resourceconnector.cdn.profile.secret:0' = [
  for s in secrets: {
    name: '${s.secretName}-secretDeploy'
    dependsOn: [frontDoor]
    params: {
      profileName: frontDoorProfileName
      name: s.secretName
      type: 'CustomerCertificate'
      subjectAlternativeNames: s.subjectAlternativeNames
      secretSourceResourceId: 'subscriptions/${subscription().subscriptionId}/resourceGroups/${resourceGroup().name}/providers/Microsoft.KeyVault/vaults/${s.keyVault}/secrets/${s.certificateName}'
      useLatestVersion: true
    }
  }
]

module frontDoorWebApplicationFirewallPolicy 'ts/modules:ms.resourceconnector.network.frontdoorwebapplicationfirewallpolicy:0.3.0' = [
  for sr in frontDoorWebApplicationFirewallPolicies: {
    name: '${sr.name}-AfdWAFDeployment'
    dependsOn: [frontDoor]
    params: {
      name: sr.name
      customRules: sr.customRules
      managedRules: sr.managedRules
      policySettings: sr.policySettings
      sku: sr.sku
    }
  }
]

