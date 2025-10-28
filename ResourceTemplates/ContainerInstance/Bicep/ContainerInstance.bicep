param containerInstances array
@secure()
param acrUsername string
@secure()
param acrPassword string
@secure()
param storageAccountKey string

module containerInstance 'ts/modules:ms.containerinstance.containergroups:0.4.0' = [
  for ci in containerInstances: {
    name: '${ci.name}-Deploy'
    params: {
      name: ci.name
      containers: ci.containers
      ipAddressPorts: ci.ipAddressPorts
      osType: ci.?osType ?? 'Linux'
      restartPolicy: ci.?restartPolicy ?? 'Always'
      ipAddressType: ci.?ipAddressType ?? 'Public'
      imageRegistryCredentials: [
        {
          server: ci.imageRegistryCredentials[0].server
          username: acrUsername
          password: acrPassword
        }
      ]
      dnsNameLabel: ci.?dnsNameLabel ?? ''
      volumes: [
        {
          name: ci.volumes[0].name
          azureFile: {
            shareName: ci.volumes[0].azureFile.shareName
            storageAccountName: ci.volumes[0].azureFile.storageAccountName
            storageAccountKey: storageAccountKey
          }
        }
      ]
      subnetId: ci.?subnetId ?? ''
    }
  }
]
