using './../FrontDoorProfile.bicep'

param frontDoorProfileName = 'ig-stg-afd-Product1'

param roleAssignments = [
  {
    objectId: '569a7f41-2bf4-4203-a89f-50ff04915988' //DEV
  }
  {
    objectId: 'e6e461cf-c264-4c57-96b8-c3215f1bc791' //TST
  }
  {
    objectId: '7f03305e-24e8-4ed0-8293-c842099b76bf' //STG
  }
]

//param rulesets = json(readEnvironmentVariable('adfRulesetsJson', '[]'))

//param secrets = json(readEnvironmentVariable('adfSecretsJson', '[]'))
param secrets = [
  {
    cdnProfileName: 'ig-stg-afd-Product1'
    secretName: 'Product1SSLCertificate'
    subjectAlternativeNames: []
    keyVault: 'WEU-STG01-AKV-GGGEN01'
    certificateName: 'Product1SSLCertificate'
  }
]

param frontDoorWebApplicationFirewallPolicies = [
  {
    name: 'Product1WAF'
    customRules: null
    managedRules: {
      managedRuleSets: [
        {
          ruleSetType: 'Microsoft_DefaultRuleSet'
          ruleSetVersion: '2.0'
          ruleSetAction: 'Block'
          ruleGroupOverrides: []
          exclusions: []
        }
        {
          ruleSetType: 'Microsoft_BotManagerRuleSet'
          ruleSetVersion: '1.0'
          ruleGroupOverrides: []
          exclusions: []
        }
      ]
    }
    policySettings: {
      enabledState: 'Enabled'
      mode: 'Prevention'
      customBlockResponseStatusCode: 403
      customBlockResponseBody: 'UmVxdWVzdCBibG9ja2VkIGJ5IGEgV0FGIHJ1bGU='
      requestBodyCheck: 'Enabled'
    }
    sku: 'Premium_AzureFrontDoor'
  }
]
