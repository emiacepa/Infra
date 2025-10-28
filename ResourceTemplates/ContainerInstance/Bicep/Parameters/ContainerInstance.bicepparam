using './../ContainerInstance.bicep'

param containerInstances = [
  {
    name: readEnvironmentVariable('containerInstanceName', '__null__')
    containers: [
      {
        name: readEnvironmentVariable('containerName', '__null__')
        properties: {
          image: readEnvironmentVariable('containerImage', '__null__')
          ports: [
            {
              port: int(readEnvironmentVariable('containerPort', '0'))
              protocol: 'TCP'
            }
          ]
          environmentVariables: json(readEnvironmentVariable('containerEnvironmentVariables', '[]'))
          resources: {
            requests: {
              cpu: int(readEnvironmentVariable('containerCpu', '0'))
              memoryInGB: int(readEnvironmentVariable('containerMemoryInGB', '0'))
            }
          }
          volumeMounts: json(readEnvironmentVariable('containerVolumeMounts', '[]'))
        }
      }
    ]
    ipAddressPorts: [
      {
        port: int(readEnvironmentVariable('containerPort', '0'))
        protocol: 'TCP'
      }
    ]
    osType: readEnvironmentVariable('containerOsType', '__null__')
    restartPolicy: readEnvironmentVariable('containerRestartPolicy', '__null__')
    ipAddressType: readEnvironmentVariable('containerIpAddressType', '__null__')
    imageRegistryCredentials: [
      {
        server: readEnvironmentVariable('acrServer', '__null__')
      }
    ]
    dnsNameLabel: readEnvironmentVariable('containerDnsNameLabel', '__null__')
    volumes: [
      {
        name: readEnvironmentVariable('volumeName', '__null__')
        azureFile: {
          shareName: readEnvironmentVariable('fileShareName', '__null__')
          storageAccountName: readEnvironmentVariable('storageAccountName', '__null__')
        }
      }
    ]
  }
]

param acrUsername = getSecret(readEnvironmentVariable('keyVaultSubscriptionId', '__null__'), readEnvironmentVariable('keyVaultResourceGroup', '__null__'), readEnvironmentVariable('keyVaultName', '__null__'), readEnvironmentVariable('acrUsernameSecretName', '__null__'))
param acrPassword = getSecret(readEnvironmentVariable('keyVaultSubscriptionId', '__null__'), readEnvironmentVariable('keyVaultResourceGroup', '__null__'), readEnvironmentVariable('keyVaultName', '__null__'), readEnvironmentVariable('acrPasswordSecretName', '__null__'))
param storageAccountKey = getSecret(readEnvironmentVariable('keyVaultSubscriptionId', '__null__'), readEnvironmentVariable('keyVaultResourceGroup', '__null__'), readEnvironmentVariable('keyVaultName', '__null__'), readEnvironmentVariable('storageAccountKeySecretName', '__null__'))
