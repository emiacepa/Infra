param automationAccounts array


module automationAccount 'ts/modules:ms.resourceconnector.automation.account:0.11.2230-prerelease' = [
  for aa in automationAccounts: {
    name: '${aa.name}-Deploy'
    params: {
      name: aa.name
      managedIdentities: {
        systemAssigned: true
      }
      variables: [for v in aa.vars: {
        name: v.name
        value: v.value 
      }]
      runbooks: [for rb in aa.runbooks: {
        name: rb.name
        type: rb.type
        logProgress: rb.logProgress
        logVerbose: rb.logVerbose
        description: rb.description
      }]
      skuName: 'Basic'
      publicNetworkAccess: 'Enabled'
    }
  }
]
