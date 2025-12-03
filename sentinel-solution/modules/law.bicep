//This module provisions the foundational storage. It enables the SecurityInsights (Sentinel) solution on the workspace.
// modules/law.bicep
@description('The region for the workspace')
param location string
@description('The name of the Log Analytics Workspace')
param workspaceName string
@description('Retention period in days')
param retentionDays int = 90

resource law 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: workspaceName
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: retentionDays
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

// Enable Microsoft Sentinel (SecurityInsights)
resource sentinel 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  name: 'SecurityInsights(${workspaceName})'
  location: location
  properties: {
    workspaceResourceId: law.id
  }
  plan: {
    name: 'SecurityInsights(${workspaceName})'
    product: 'OMSGallery/SecurityInsights'
    publisher: 'Microsoft'
    promotionCode: ''
  }
}

// Explicitly onboard to Sentinel
resource sentinelOnboarding 'Microsoft.SecurityInsights/onboardingStates@2023-02-01' = {
  name: 'default'
  scope: law
  properties: {}
}

// Create custom table for CEF ingestion
resource customTable 'Microsoft.OperationalInsights/workspaces/tables@2022-10-01' = {
  name: 'CriblCEF_CL'
  parent: law
  properties: {
    schema: {
      name: 'CriblCEF_CL'
      columns: [
        { name: 'TimeGenerated', type: 'datetime' }
        { name: 'DeviceVendor', type: 'string' }
        { name: 'DeviceProduct', type: 'string' }
        { name: 'DeviceVersion', type: 'string' }
        { name: 'DeviceEventClassId', type: 'string' }
        { name: 'Name', type: 'string' }
        { name: 'Severity', type: 'string' }
        { name: 'SourceIP', type: 'string' }
        { name: 'DestinationIP', type: 'string' }
        { name: 'SourcePort', type: 'int' }
        { name: 'DestinationPort', type: 'int' }
        { name: 'Protocol', type: 'string' }
      ]
    }
    retentionInDays: retentionDays
  }
}

output workspaceId string = law.id
output workspaceResourceId string = law.id