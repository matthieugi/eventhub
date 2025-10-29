// Event Hub Premium namespace and event hub for API Management logging
@description('Event Hub namespace name')
param namespaceName string

@description('Event Hub name')
param eventHubName string

@description('Azure region for resources')
param location string = resourceGroup().location

@description('Tags to apply to resources')
param tags object = {}

@description('Event Hub namespace capacity (Premium SKU supports 1, 2, 4, 8, 16)')
@allowed([1, 2, 4, 8, 16])
param capacity int = 1

@description('Maximum days to retain events')
@minValue(1)
@maxValue(90)
param messageRetentionInDays int = 7

@description('Number of partitions for the event hub')
@minValue(1)
@maxValue(32)
param partitionCount int = 4

@description('Enable private endpoint for Event Hub')
param enablePrivateEndpoint bool = true

@description('Private endpoint subnet ID')
param privateEndpointSubnetId string = ''

@description('Private DNS zone ID for Event Hub')
param privateDnsZoneId string = ''

// Event Hub namespace with Premium SKU for enterprise features
resource eventHubNamespace 'Microsoft.EventHub/namespaces@2024-01-01' = {
  name: namespaceName
  location: location
  tags: tags
  sku: {
    name: 'Premium'
    tier: 'Premium'
    capacity: capacity
  }
  properties: {
    minimumTlsVersion: '1.2'
    publicNetworkAccess: enablePrivateEndpoint ? 'Disabled' : 'Enabled'
    disableLocalAuth: false
    zoneRedundant: true
    isAutoInflateEnabled: false
    kafkaEnabled: true
  }
  identity: {
    type: 'SystemAssigned'
  }
}

// Private endpoint for Event Hub (if enabled)
resource eventHubPrivateEndpoint 'Microsoft.Network/privateEndpoints@2023-11-01' = if (enablePrivateEndpoint && !empty(privateEndpointSubnetId)) {
  name: '${namespaceName}-pe'
  location: location
  tags: tags
  properties: {
    subnet: {
      id: privateEndpointSubnetId
    }
    privateLinkServiceConnections: [
      {
        name: '${namespaceName}-pe-connection'
        properties: {
          privateLinkServiceId: eventHubNamespace.id
          groupIds: [
            'namespace'
          ]
        }
      }
    ]
  }
}

// Private DNS zone group for Event Hub private endpoint
resource eventHubPrivateDnsZoneGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2023-11-01' = if (enablePrivateEndpoint && !empty(privateEndpointSubnetId) && !empty(privateDnsZoneId)) {
  parent: eventHubPrivateEndpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'eventhub-config'
        properties: {
          privateDnsZoneId: privateDnsZoneId
        }
      }
    ]
  }
}

// Event hub for API Management logs
resource eventHub 'Microsoft.EventHub/namespaces/eventhubs@2024-01-01' = {
  parent: eventHubNamespace
  name: eventHubName
  properties: {
    messageRetentionInDays: messageRetentionInDays
    partitionCount: partitionCount
  }
}

// Outputs
output namespaceName string = eventHubNamespace.name
output eventHubName string = eventHub.name
output resourceId string = eventHubNamespace.id
output serviceBusEndpoint string = eventHubNamespace.properties.serviceBusEndpoint
output namespaceId string = eventHubNamespace.id
output privateEndpointId string = enablePrivateEndpoint && !empty(privateEndpointSubnetId) ? eventHubPrivateEndpoint.id : ''
