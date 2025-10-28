using '../../FunctionWebtests.bicep'

param webSites = [
  {
    name: readEnvironmentVariable('secondaryThumbnailName', '__null__')
    insightsName: readEnvironmentVariable('stdAppInsightsNameSecondary', '__null__')
  }
]

param tests = json(readEnvironmentVariable('ThumbnailFunctionWebTestsSecondary', '[]'))
