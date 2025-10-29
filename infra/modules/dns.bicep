// Private DNS zones for Event Hub and API Management name resolution
@description('Virtual Network ID for DNS zone linking')
param vnetId string

@description('Virtual Network name for resource naming')
param vnetName string

@description('Tags to apply to resources')
param tags object = {}

// Private DNS zone for Event Hub
resource eventHubPrivateDnsZone 'Microsoft.Network/privateDnsZones@2020-06-01' = {
  name: 'privatelink.servicebus.windows.net'
  location: 'global'
  tags: tags
  properties: {}
}

// Private DNS zone for API Management
resource apimPrivateDnsZone 'Microsoft.Network/privateDnsZones@2020-06-01' = {
  name: 'privatelink.azure-api.net'
  location: 'global'
  tags: tags
  properties: {}
}

// Link Event Hub private DNS zone to VNet
resource eventHubDnsZoneLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: eventHubPrivateDnsZone
  name: '${vnetName}-eventhub-link'
  location: 'global'
  tags: tags
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetId
    }
  }
}

// Link API Management private DNS zone to VNet
resource apimDnsZoneLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: apimPrivateDnsZone
  name: '${vnetName}-apim-link'
  location: 'global'
  tags: tags
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetId
    }
  }
}

// Outputs
output eventHubPrivateDnsZoneId string = eventHubPrivateDnsZone.id
output eventHubPrivateDnsZoneName string = eventHubPrivateDnsZone.name
output apimPrivateDnsZoneId string = apimPrivateDnsZone.id
output apimPrivateDnsZoneName string = apimPrivateDnsZone.name
