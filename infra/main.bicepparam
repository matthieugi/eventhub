using './main.bicep'

// Environment configuration
param environmentName = readEnvironmentVariable('AZURE_ENV_NAME', 'cnpps')
param location = readEnvironmentVariable('AZURE_LOCATION', 'France Central')

// Optional service-specific overrides
param apimServiceName = readEnvironmentVariable('APIM_SERVICE_NAME', 'apimintdev')
param eventHubNamespaceName = readEnvironmentVariable('EVENTHUB_NAMESPACE_NAME', 'hubnsdev')
param eventHubName = readEnvironmentVariable('EVENTHUB_NAME', 'hub')

// Publisher information for API Management
param publisherName = readEnvironmentVariable('APIM_PUBLISHER_NAME', 'Contoso')
param publisherEmail = readEnvironmentVariable('APIM_PUBLISHER_EMAIL', 'matg@microsoft.com')

// Private connectivity configuration
param enablePrivateConnectivity = bool(readEnvironmentVariable('ENABLE_PRIVATE_CONNECTIVITY', 'false'))
param vnetName = readEnvironmentVariable('VNET_NAME', '')
param vnetAddressPrefix = readEnvironmentVariable('VNET_ADDRESS_PREFIX', '10.0.0.0/16')
param apimSubnetAddressPrefix = readEnvironmentVariable('APIM_SUBNET_PREFIX', '10.0.1.0/24')
param privateEndpointSubnetAddressPrefix = readEnvironmentVariable('PE_SUBNET_PREFIX', '10.0.2.0/24')
