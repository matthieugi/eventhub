// Main Bicep template for API Management v2 Standard and Event Hub Premium
// This template provisions the core infrastructure components with proper RBAC configuration

targetScope = 'resourceGroup'

@minLength(1)
@maxLength(50)
@description('Name of the the environment which is used to generate a short unique hash used in all resources.')
param environmentName string

@minLength(1)
@description('Primary location for all resources')
param location string

@description('API Management service name')
param apimServiceName string = ''

@description('Event Hub namespace name')
param eventHubNamespaceName string = ''

@description('Event Hub name for logging')
param eventHubName string = 'hubnsdev'

@description('Publisher name for API Management')
param publisherName string = 'Contoso'

@description('Publisher email for API Management')
param publisherEmail string = 'matg@microsoft.com'

@description('Enable private connectivity with VNet integration')
param enablePrivateConnectivity bool = false

@description('Virtual Network name')
param vnetName string = ''

@description('VNet address prefix')
param vnetAddressPrefix string = '10.0.0.0/16'

@description('API Management subnet address prefix')
param apimSubnetAddressPrefix string = '10.0.1.0/24'

@description('Private endpoints subnet address prefix')
param privateEndpointSubnetAddressPrefix string = '10.0.2.0/24'

// Variables for resource naming
var resourceToken = toLower(uniqueString(subscription().id, environmentName, location))
var tags = { 'azd-env-name': environmentName }

// Resource names with fallbacks
var actualApimServiceName = '${apimServiceName}${resourceToken}'
var actualEventHubNamespaceName = '${eventHubNamespaceName}${resourceToken}'
var actualVnetName = '${vnetName}${resourceToken}'

// Deploy Virtual Network and networking components (if private connectivity is enabled)
module networking './modules/networking.bicep' = {
  name: 'networking'
  params: {
    vnetName: actualVnetName
    location: location
    tags: tags
    vnetAddressPrefix: vnetAddressPrefix
    apimSubnetAddressPrefix: apimSubnetAddressPrefix
    privateEndpointSubnetAddressPrefix: privateEndpointSubnetAddressPrefix
  }
}

// Deploy Private DNS zones (if private connectivity is enabled)
module privateDns './modules/dns.bicep' = {
  name: 'private-dns'
  params: {
    vnetId: networking.outputs.vnetId
    vnetName: actualVnetName
    tags: tags
  }
}

// Deploy Event Hub namespace and event hub
module eventHub './modules/eventhub.bicep' = {
  name: 'eventhub'
  params: {
    namespaceName: actualEventHubNamespaceName
    eventHubName: eventHubName
    location: location
    tags: tags
    enablePrivateEndpoint: enablePrivateConnectivity
    privateEndpointSubnetId: networking.outputs.privateEndpointSubnetId
    privateDnsZoneId: privateDns.outputs.eventHubPrivateDnsZoneId
  }
}

// Deploy API Management service
module apiManagement './modules/apim.bicep' = {
  name: 'apimanagement'
  params: {
    name: actualApimServiceName
    location: location
    publisherName: publisherName
    publisherEmail: publisherEmail
    tags: tags
    enableVnetIntegration: enablePrivateConnectivity
    apimSubnetId: networking.outputs.apimSubnetId
    eventHubNamespaceName: eventHub.outputs.namespaceName
    eventHubName: eventHub.outputs.eventHubName
    virtualNetworkType: 'External'
  }
}

// Outputs
output AZURE_LOCATION string = location
output AZURE_TENANT_ID string = tenant().tenantId
output RESOURCE_GROUP_NAME string = resourceGroup().name

output APIM_SERVICE_NAME string = apiManagement.outputs.name
output APIM_GATEWAY_URL string = apiManagement.outputs.gatewayUrl
output APIM_MANAGEMENT_URL string = apiManagement.outputs.managementUrl
output APIM_PRINCIPAL_ID string = apiManagement.outputs.principalId

output EVENTHUB_NAMESPACE_NAME string = eventHub.outputs.namespaceName
output EVENTHUB_NAME string = eventHub.outputs.eventHubName
output EVENTHUB_FQDN string = eventHub.outputs.serviceBusEndpoint

output VNET_NAME string = networking.outputs.vnetName
output VNET_ID string = networking.outputs.vnetId
output APIM_SUBNET_ID string = networking.outputs.apimSubnetId
output PRIVATE_ENDPOINT_SUBNET_ID string = networking.outputs.privateEndpointSubnetId

output EVENTHUB_PRIVATE_DNS_ZONE_NAME string = privateDns.outputs.eventHubPrivateDnsZoneName
output APIM_PRIVATE_DNS_ZONE_NAME string = privateDns.outputs.apimPrivateDnsZoneName
