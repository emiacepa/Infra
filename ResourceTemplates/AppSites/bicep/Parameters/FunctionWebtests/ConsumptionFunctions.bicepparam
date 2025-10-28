using '../../FunctionWebtests.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('frameworkFunctionsName', '__null__')
    insightsName: readEnvironmentVariable('AppInsightsName', '__null__')
  }
]

param tests = json(readEnvironmentVariable('FunctionWebTests', '[]'))
