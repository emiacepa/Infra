param apiManagements array


module APIManagement 'ts/modules:ms.apimanagement.service:0.4.0' = [
  for am in apiManagements: {
    name: '${am.name}-Deploy'
    params: {
      name: am.name
      publisherEmail: am.publisherEmail
      publisherName: am.publisherName
      sku: am.skuName
      notificationSenderEmail: am.notificationSenderEmail
      hostnameConfigurations: [
          {
              type: 'Proxy'
              hostName: '${am.name}.azure-api.net'
              negotiateClientCertificate: false
              defaultSslBinding: true
              certificateSource: 'BuiltIn'
          }
          {
              type: 'DeveloperPortal'
              hostName: am.DeveloperPortalHostName
              keyVaultId: am.DeveloperPortalKeyVaultId
              certificateSource: 'KeyVault'
              negotiateClientCertificate: false
              defaultSslBinding: false
          }
      ] 
      systemAssignedIdentity: true      
      customProperties: {
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Protocols.Tls10': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Protocols.Tls11': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Protocols.Ssl30': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Ciphers.TripleDes168': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Backend.Protocols.Tls10': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Backend.Protocols.Tls11': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Security.Backend.Protocols.Ssl30': 'False'
        'Microsoft.WindowsAzure.ApiManagement.Product1.Protocols.Server.Http2': 'False'
      }
      identityProviders: [
        {
          allowedTenants: [
            'innovation.group'
          ]
          name: 'aad'
          authority: 'login.windows.net'
          clientId: am.clientId
          clientSecret: am.clientSecret
        }
      ]
    }
  }
]
