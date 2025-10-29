// Virtual Network with subnets for API Management and private endpoints
@description('Virtual Network name')
param vnetName string

@description('Azure region for resources')
param location string = resourceGroup().location

@description('Tags to apply to resources')
param tags object = {}

@description('VNet address prefix')
param vnetAddressPrefix string = '10.0.0.0/16'

@description('API Management subnet address prefix')
param apimSubnetAddressPrefix string = '10.0.1.0/24'

@description('Private endpoints subnet address prefix')
param privateEndpointSubnetAddressPrefix string = '10.0.2.0/24'

@description('Gateway subnet address prefix (for VPN/ExpressRoute if needed)')
param gatewaySubnetAddressPrefix string = '10.0.0.0/24'

// Virtual Network
resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: gatewaySubnetAddressPrefix
        }
      }
      {
        name: 'apim-subnet'
        properties: {
          addressPrefix: apimSubnetAddressPrefix
          delegations: [
            {
              name: 'Microsoft.Web.serverFarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
            }
          ]
        }
      }
      {
        name: 'private-endpoints-subnet'
        properties: {
          addressPrefix: privateEndpointSubnetAddressPrefix
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
  }
}

// Outputs
output vnetId string = vnet.id
output vnetName string = vnet.name
output apimSubnetId string = vnet.properties.subnets[1].id
output privateEndpointSubnetId string = vnet.properties.subnets[2].id
output gatewaySubnetId string = vnet.properties.subnets[0].id
