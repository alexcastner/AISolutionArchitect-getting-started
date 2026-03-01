@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Unique name for the Azure OpenAI resource')
param openAiName string = 'gettingstarted-oai-${uniqueString(resourceGroup().id)}'

@description('Model to deploy (e.g. gpt-4o)')
param modelName string = 'gpt-4o'

@description('Model version')
param modelVersion string = '2024-11-20'

@description('Deployment SKU capacity (thousands of tokens per minute)')
param modelCapacity int = 10

@description('Principal ID of the user to grant the Cognitive Services OpenAI User role')
param userPrincipalId string

@description('Additional principal IDs to grant the Cognitive Services OpenAI Contributor role (e.g. Visual Studio identity)')
param additionalPrincipalIds array = []

// ---------- Azure OpenAI Account ----------
resource openAi 'Microsoft.CognitiveServices/accounts@2024-10-01' = {
  name: openAiName
  location: location
  kind: 'OpenAI'
  sku: {
    name: 'S0'
  }
  properties: {
    customSubDomainName: openAiName
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: true // enforce Entra ID authentication only
  }
}

// ---------- Model Deployment ----------
resource deployment 'Microsoft.CognitiveServices/accounts/deployments@2024-10-01' = {
  parent: openAi
  name: modelName
  sku: {
    name: 'Standard'
    capacity: modelCapacity
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: modelName
      version: modelVersion
    }
  }
}

// ---------- RBAC: Cognitive Services OpenAI Contributor ----------
// Role definition ID for "Cognitive Services OpenAI Contributor"
var cognitiveServicesOpenAIContributorRoleId = 'a001fd3d-188f-4b5d-821b-7da978bf7442'

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(openAi.id, userPrincipalId, cognitiveServicesOpenAIContributorRoleId)
  scope: openAi
  properties: {
    principalId: userPrincipalId
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', cognitiveServicesOpenAIContributorRoleId)
    principalType: 'User'
  }
}

resource additionalRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for principalId in additionalPrincipalIds: {
  name: guid(openAi.id, principalId, cognitiveServicesOpenAIContributorRoleId)
  scope: openAi
  properties: {
    principalId: principalId
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', cognitiveServicesOpenAIContributorRoleId)
    principalType: 'User'
  }
}]
