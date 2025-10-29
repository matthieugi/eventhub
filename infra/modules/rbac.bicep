// RBAC configuration to grant API Management permissions to send to Event Hub
@description('Event Hub namespace name')
param eventHubNamespaceName string

@description('API Management service principal ID')
param apimPrincipalId string

// Reference to existing Event Hub namespace
resource eventHubNamespace 'Microsoft.EventHub/namespaces@2024-01-01' existing = {
  name: eventHubNamespaceName
}

// Azure Event Hubs Data Sender role definition ID
// This role allows sending data to Event Hubs
var eventHubsDataSenderRoleId = '2b629674-e913-4c01-ae53-ef4638d8f975'

// Role assignment for API Management to send messages to Event Hub
resource apimEventHubSenderRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(eventHubNamespace.id, apimPrincipalId, eventHubsDataSenderRoleId)
  scope: eventHubNamespace
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', eventHubsDataSenderRoleId)
    principalId: apimPrincipalId
    principalType: 'ServicePrincipal'
  }
}

// Outputs
output roleAssignmentId string = apimEventHubSenderRole.id
output roleDefinitionId string = eventHubsDataSenderRoleId
output apimEventHubSenderRole object = apimEventHubSenderRole
