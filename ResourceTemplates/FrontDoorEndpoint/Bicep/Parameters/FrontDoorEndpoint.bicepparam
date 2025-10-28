using './../FrontDoorEndpoint.bicep'

param profileSubscription = readEnvironmentVariable('afdProfileSubscriptionId', '__null__')
param profileResourceGroup = readEnvironmentVariable('afdProfileResourceGroupName', '__null__')
param cdnProfileName = readEnvironmentVariable('afdProfileName', '__null__')
param afdEndPointName = readEnvironmentVariable('afdEndpointName', '__null__')

param routes = json(readEnvironmentVariable('afdRoutesJson', '[]'))

param customDomains = json(readEnvironmentVariable('afdCustomDomainsJson', '[]'))

param originGroups = json(readEnvironmentVariable('afdOriginGroupsJson', '[]'))

param rulesets = json(readEnvironmentVariable('afdRulesetsJson', '[]'))

param rules = json(readEnvironmentVariable('afdRulesJson', '[]'))

param securityPolicies = json(readEnvironmentVariable('afdsecurityPoliciesJson', '[]'))
