using '../../AutoScaleSettings.bicep'

param hostingPlanName = readEnvironmentVariable('SecondaryRulesEngineHostingPlanName', '__null__')
param autoScaleEnv = readEnvironmentVariable('environment', '__null__')
param enableAutoScale = readEnvironmentVariable('enableAppServicePlanAutoScale', '__null__') == 'true'

param scaleSettings = {
  memoryOutThreshold: int(readEnvironmentVariable('hostingPlanScaleMemoryOutThreshold', '0'))
  memoryInThreshold: int(readEnvironmentVariable('hostingPlanScaleMemoryInThreshold', '0'))
  cpuOutThreshold: int(readEnvironmentVariable('hostingPlanScaleCPUOutThreshold', '0'))
  cpuInThreshold: int(readEnvironmentVariable('hostingPlanScaleCPUInThreshold', '0'))
  scaleOutCooldown: 'PT5M'
  scaleInCooldown: 'PT10M'
  scaleOutTimeWindow: 'PT5M'
  scaleInTimeWindow: 'PT10M'
}
param appServiceName = readEnvironmentVariable('SecondaryRulesEngineName', '__null__')
param prodMinDefaultInstanceCount = int(readEnvironmentVariable('prodMinDefaultInstanceCount', '0'))
param prodMaxInstanceCount = int(readEnvironmentVariable('prodMaxInstanceCount', '0'))
param testMinDefaultInstanceCount = int(readEnvironmentVariable('testMinDefaultInstanceCount', '0'))
param testMaxInstanceCount = int(readEnvironmentVariable('testMaxInstanceCount', '0'))
param defaultMinDefaultInstanceCount = int(readEnvironmentVariable('defaultMinDefaultInstanceCount', '0'))
param defaultMaxInstanceCount = int(readEnvironmentVariable('defaultMaxInstanceCount', '0'))
param prodDailyScaleDefaultInstanceCount  = int(readEnvironmentVariable('prodDailyScaleDefaultInstanceCount', '0'))
param testDailyScaleDefaultInstanceCount  = int(readEnvironmentVariable('testDailyScaleDefaultInstanceCount', '0'))
param skuCode =  readEnvironmentVariable('WebHostingPlanSkuCode', '__null__')
