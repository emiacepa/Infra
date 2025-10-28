using './../IG-Compute-v1.0-2_BA.bicep'
param existingVNETName = readEnvironmentVariable('existingVNETName', '__null__')
param existingVNETRG = readEnvironmentVariable('existingVNETRG', '__null__')
param existingSubnetName = readEnvironmentVariable('existingSubnetName', '__null__')
param vmName = '--vmName--'
param vmSize = 'Standard_F16s_v2'
param availSet = 'no'
param availSetName = ''
param vmAdminUsername = 'igadmin'
param vmAdminPassword = '--VMPassword--'
param OSDiskType = 'Premium_LRS'
param DataDiskType = 'Premium_LRS'
param OSVer = '2025-datacenter-azure-edition'
param VMType = 'igvm'
param imageReferenceId = '--ImageRef--'
