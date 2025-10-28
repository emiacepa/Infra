using '../../FunctionWebtests.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('frameworkFunctionsNameSecondary', '__null__')
    insightsName: readEnvironmentVariable('stdAppInsightsNameSecondary', '__null__')
  }
]

param tests = json(readEnvironmentVariable('FunctionWebTestsSecondary', '[]'))
