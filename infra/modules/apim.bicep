// API Management v2 Standard with system-managed identity
@description('API Management service name')
param name string

@description('Azure region for resources')
param location string = resourceGroup().location

@description('Publisher name')
param publisherName string

@description('Publisher email')
param publisherEmail string

@description('Tags to apply to resources')
param tags object = {}

@description('API Management SKU')
param sku string = 'StandardV2'

@description('API Management capacity')
@minValue(1)
@maxValue(10)
param capacity int = 1

@description('Enable VNet integration for API Management')
param enableVnetIntegration bool = true

@description('API Management subnet ID for VNet integration')
param apimSubnetId string = ''

@description('Virtual network type - Internal or External')
@allowed(['Internal', 'External', 'None'])
param virtualNetworkType string = 'Internal'

@description('Event Hub namespace name for logging integration')
param eventHubNamespaceName string = ''

@description('Event Hub name for logging integration')
param eventHubName string = ''

var apimGlobalPolicy = loadTextContent('apim-global-policy.xml')

// Role assignment module to grant APIM access to Event Hub
module rbac './rbac.bicep' = {
  name: 'apim-to-eventhub-rbac'
  params: {
    apimPrincipalId: apiManagement.identity.principalId
    eventHubNamespaceName: eventHubNamespaceName
  }
} 

// API Management service with system-managed identity
resource apiManagement 'Microsoft.ApiManagement/service@2023-05-01-preview' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: sku
    capacity: capacity
  }
  properties: {
    publisherName: publisherName
    publisherEmail: publisherEmail
    virtualNetworkType: enableVnetIntegration && !empty(apimSubnetId) ? virtualNetworkType : 'None'
    virtualNetworkConfiguration: enableVnetIntegration && !empty(apimSubnetId) ? {
      subnetResourceId: apimSubnetId
    } : null
    // Security settings
    customProperties: {
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Protocols.Tls10': 'False'
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Protocols.Tls11': 'False'
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Protocols.Ssl30': 'False'
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Backend.Protocols.Tls10': 'False'
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Backend.Protocols.Tls11': 'False'
      'Microsoft.WindowsAzure.ApiManagement.Gateway.Security.Backend.Protocols.Ssl30': 'False'
    }
  }
  identity: {
    type: 'SystemAssigned'
  }
}

resource hubApi 'Microsoft.ApiManagement/service/apis@2023-05-01-preview' = {
  parent: apiManagement
  name: 'hub-api'
  properties: {
    displayName: 'Hub Gateway'
    serviceUrl: 'https://${eventHubNamespaceName}.servicebus.windows.net'
    path: '/hub'
    protocols: [
      'https'
    ]
  }
}

resource hubApiPolicy 'Microsoft.ApiManagement/service/apis/policies@2024-10-01-preview' = {
  parent: hubApi
  name: 'policy'
  properties: {
    format: 'rawxml'
    value: apimGlobalPolicy
  }
  dependsOn: [
    hubLogger
  ]
}

resource hubApiOperation 'Microsoft.ApiManagement/service/apis/operations@2023-05-01-preview' = {
  parent: hubApi
  name: 'send-event'
  properties: {
    displayName: 'Send Event'
    method: 'POST'
    urlTemplate: '/events'
    request: {
      queryParameters: []
      headers: []
      representations: []
    }
    responses: []
  }
}

resource hubLogger 'Microsoft.ApiManagement/service/loggers@2023-05-01-preview' = {
  parent: apiManagement
  name: 'hub-eventhub-logger'
  properties: {
    loggerType: 'azureEventHub'
    description: 'Logger for Hub Gateway to Event Hub'
    credentials: {
      endpointAddress: '${eventHubNamespaceName}.servicebus.windows.net'
      identityClientId: 'systemAssigned'
      name: eventHubName
    }
    isBuffered: true
  }
    dependsOn: [
      rbac
    ]
}

// Outputs
output name string = apiManagement.name
output resourceId string = apiManagement.id
output gatewayUrl string = apiManagement.properties.gatewayUrl
output managementUrl string = apiManagement.properties.managementApiUrl
output principalId string = apiManagement.identity.principalId
output tenantId string = apiManagement.identity.tenantId
