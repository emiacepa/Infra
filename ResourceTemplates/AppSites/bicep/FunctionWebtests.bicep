param webSites array
param tests object
param location string = resourceGroup().location

resource webTests 'Microsoft.Insights/webtests@2022-06-15' = [
  for test in tests.webTests: {
    name: 'PingTest-${webSites[0].name}-${test.name}'
    location: location
    tags: {
      'hidden-link:/subscriptions/${subscription().subscriptionId}/resourceGroups/${resourceGroup().name}/providers/Microsoft.Insights/components/${webSites[0].insightsName}': 'Resource'
    }
    properties: {
      SyntheticMonitorId: 'PingTest-${webSites[0].name}-${test.name}'
      Name: 'PingTest-${webSites[0].name}-${test.name}'
      Description: 'Basic ping test'
      Enabled: true
      Frequency: 300
      Timeout: 120
      Kind: 'ping'
      RetryEnabled: true
      Locations: test.locations
      Configuration: {
        WebTest: '<WebTest xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns="http://microsoft.com/schemas/VisualStudio/TeamTest/2010" Name="PingTest-${webSites[0].name}-${test.name}" Id="${guid('webTest-${webSites[0].name}-${test.name}')}" Enabled="True" CssProjectStructure="" CssIteration="" Timeout="120" WorkItemIds="" Description="Basic ping test" CredentialUserName="" CredentialPassword="" PreAuthenticate="True" Proxy="default" StopOnError="False" RecordedResultFile="" ResultsLocale=""><Items><Request Method="GET" Guid="${guid('request-${webSites[0].name}-${test.name}')}" Version="1.1" Url="${test.path}" ThinkTime="0" Timeout="300" ParseDependentRequests="True" FollowRedirects="True" RecordResult="True" Cache="False" ResponseTimeGoal="0" Encoding="utf-8" ExpectedHttpStatusCode="200" ExpectedResponseUrl="" ReportingName="" IgnoreHttpStatusCode="False" /></Items></WebTest>'
      }
    }
  }
]
