using '../SignalR.bicep'

param signalRs = [
  {
    name: readEnvironmentVariable('SignalRName', '__null__')
    keyVaultName: readEnvironmentVariable('KeyvaultName', '__null__')
    serviceMode: readEnvironmentVariable('SignalRServiceMode', '__null__')
    enableUpstreamUrls: bool(readEnvironmentVariable('SignalREnableUpstreamUrls', 'false'))
    upstreamTemplateResource: readEnvironmentVariable('SignalRUpstreamTemplateResource', '__null__')
  }
]
