// Template for deploying a virtual machine in an existing VNET and subnet
@description('Existing VNET that contains the domain controller')
param existingVNETName string

@description('Existing VNET Resource Group')
param existingVNETRG string

@description('Existing subnet that contains the domain controller')
param existingSubnetName string

@description('Unique public DNS prefix for the deployment. The fqdn will look something like \'<dnsname>.westus.cloudapp.azure.com\'. Up to 62 chars, digits or dashes, lowercase, should start with a letter: must conform to \'^[a-z][a-z0-9-]{1,61}[a-z0-9]$\'.')
param vmName string

@description('The size of the virtual machines')
param vmSize string = 'Standard_B2s_v2'

@description('The size of the os disk in GB')
param osDiskSizeGB int = 256

@allowed([
  'yes'
  'no'
])
param availSet string = 'no'

@description('Optional. The Availaibility Set Name to join')
param availSetName string = ''

@description('Optional. The FQDN of the AD domain')
param domainToJoin string = ''

@description('Optional. Username of the account on the domain')
param domainUsername string = ''

@description('Optional. Password of the account on the domain')
@secure()
param domainPassword string = ''

@description('Optional. Specifies an organizational unit (OU) for the domain account. Enter the full distinguished name of the OU in quotation marks. Example: \'OU=testOU; DC=domain; DC=Domain; DC=com')
param ouPath string = ''

@description('The name of the administrator of the new VM and the domain. Exclusion list: \'admin\',\'administrator')
@secure()
param vmAdminUsername string

@description('The password for the administrator account of the new VM and the domain')
@secure()
param vmAdminPassword string

@description('Storage account type for the OS managed disk')
param OSDiskType string = 'StandardSSD_LRS'

@description('Storage account type for the Data managed disk')
param DataDiskType string = 'PremiumV2_LRS'

@description('OS Version to deploy')
@allowed([
  '2022-datacenter-azure-edition'
  '2022-datacenter'
  '2019-datacenter-gensecond'
  '2025-datacenter-azure-edition'
])
param OSVer string = '2022-datacenter-azure-edition'

@description('SQL Version to deploy')
param SQLVer string?

@description('SQL Edition to deploy')
param SQLEd string?

@description('OS Type to deploy. This can either be a sql server or a vm')
@allowed([
  'sql'
  'vm'
  'igvm'
])
param VMType string = 'vm'

@description('Optional. Location for all resources.')
param location string = resourceGroup().location

@description('Reference for source image')
param imageReferenceId string

// Variables
var vnetID = resourceId(
  existingVNETRG,
  'Microsoft.Network/virtualNetworks',
  existingVNETName
)
var subnetId = '${vnetID}/subnets/${existingSubnetName}'
var availabilitySetName = availSetName
var availabilitySetId = {
  id: resourceId('Microsoft.Compute/availabilitySets', availabilitySetName)
}

// Variable for the image reference
var ostype = {
  sql: {
    publisher: 'MicrosoftSQLServer'
    offer: SQLVer
    sku: SQLEd
  }
  vm: {
    publisher: 'MicrosoftWindowsServer'
    offer: 'WindowsServer'
    sku: OSVer
  }
  igvm: {
    publisher: 'IG'
    offer: 'Windows2025'
    sku: 'Datacentre'
  }
}
output imagePublisher string = ostype[VMType].publisher
output imageOffer string = ostype[VMType].offer
output imageSku string = ostype[VMType].sku

// Create a virtual machine
module virtualMachine 'br/public:avm/res/compute/virtual-machine:0.5.3' = {
  name: '${uniqueString(deployment().name, location)}-VM'
  params: {
    // Required parameters
    adminUsername: vmAdminUsername
    location: location
    imageReference: {
      id: imageReferenceId
    }
    name: vmName
    nicConfigurations: [
      {
        ipConfigurations: [
          {
            name: 'ipconfig1'
            subnetResourceId: subnetId
          }
        ]
        nicSuffix: '-Nic0'
      }
    ]
    osDisk: {
      name: '${vmName}-OsDisk'
      caching: 'ReadWrite'
      diskSizeGB: osDiskSizeGB
      managedDisk: {
        storageAccountType: OSDiskType
      }
    }
    dataDisks: [
      {
        caching: 'ReadWrite'
        diskSizeGB: 512
        managedDisk: {
          storageAccountType: DataDiskType
        }
      }
    ]
    osType: 'Windows'
    vmSize: vmSize
    zone: 0
    availabilitySetResourceId: ((availSet == 'yes')
      ? availabilitySetId.id
      : null)

    bootDiagnostics: true

    managedIdentities: {
      systemAssigned: true
    }

    extensionDependencyAgentConfig: {
      enableAMA: true
      enabled: true
    }

    extensionNetworkWatcherAgentConfig: {
      enabled: true
    }

    extensionDomainJoinPassword: domainPassword
    extensionDomainJoinConfig: {
      enabled: ((length(domainToJoin) > 0) ? true : false)
      settings: {
        name: domainToJoin
        user: '${domainToJoin}\\${domainUsername}'
        restart: true
        options: 3
        ouPath: ouPath
      }
    }

    // Non-required parameters
    adminPassword: vmAdminPassword
  }
}
