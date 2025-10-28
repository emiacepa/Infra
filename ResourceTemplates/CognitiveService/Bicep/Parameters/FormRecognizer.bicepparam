using './../CognitiveService.bicep'

param cognitiveServices = [
  {
    name: readEnvironmentVariable('formRecognizerServicesName', '__null__')
    customSubdomainName: readEnvironmentVariable('formRecognizerServicesName', '__null__')
    kind: 'FormRecognizer'
    sku: 'S0'
    secretKeyName: readEnvironmentVariable('secretRecognizerKeyName', '__null__')
    keyVaultName: readEnvironmentVariable('keyvaultname', '__null__')
  }
]
