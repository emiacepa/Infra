using './../APIManagement.bicep'

// param AADAuthclientId = getSecret(readEnvironmentVariable('subscriptionId', '__null__'), readEnvironmentVariable('stdGenericResourceGroupName', '__null__'), readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__'), 'apimAADAuthclientId')
// param AADAuthclientSecret = getSecret(readEnvironmentVariable('subscriptionId', '__null__'), readEnvironmentVariable('stdGenericResourceGroupName', '__null__'), readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__'), 'apimAADAuthclientId')

param apiManagements = [
  {
    name: readEnvironmentVariable('apimName', '__null__')
    skuName: 'Developer'                                               
    publisherEmail: readEnvironmentVariable('APIManagementPublisherEmail', '__null__')
    publisherName: 'IG'
    notificationSenderEmail: 'apimgmt-noreply@mail.windowsazure.com' 
    DeveloperPortalHostName: readEnvironmentVariable('DeveloperPortalHostName', '__null__')
    DeveloperPortalKeyVaultId: readEnvironmentVariable('DeveloperPortalKeyVaultId', '__null__')
    clientId: '''${readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__').apimAADAuthclientId})'''
    clientSecret: '''${readEnvironmentVariable('ApplicationSharedKeyVaultName', '__null__').apimAADAuthclientId}'''
  }
]
