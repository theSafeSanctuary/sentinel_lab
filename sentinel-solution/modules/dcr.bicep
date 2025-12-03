// modules/dcr.bicep
param location string
param dcrName string
param dceId string
// Pass the Principal ID of the Cribl App Registration to assign permissions automatically
param criblAppPrincipalId string = '' 
// Workspace to ingest into
param workspaceResourceId string

// 1. Define the Schema matching CommonSecurityLog
// This represents the "contract" for the JSON data Cribl sends.
var commonSecurityLogSchema = {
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

resource dcr 'Microsoft.Insights/dataCollectionRules@2021-09-01-preview' = {
  name: dcrName
  location: location
  kind: 'Direct'
  properties: {
    description: 'Direct Ingestion DCR for Cribl Stream -> CommonSecurityLog'
    dataCollectionEndpointId: dceId
    streamDeclarations: {
      'Custom-CriblCEF': commonSecurityLogSchema
    }
    destinations: {
      logAnalytics: [
        {
          workspaceResourceId: workspaceResourceId
          name: 'sentinel-workspace'
        }
      ]
    }
    dataFlows: [
      {
        streams: [ 'Custom-CriblCEF' ]
        destinations: [ 'sentinel-workspace' ]
        transformKql: 'source'
        outputStream: 'Custom-CriblCEF_CL'
      }
    ]
  }
}

// 2. Role Assignment (Missing Area identified)
// Assign "Monitoring Metrics Publisher" role to the Cribl App Registration on this DCR
resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(criblAppPrincipalId)) {
  name: guid(dcr.id, criblAppPrincipalId, 'MonitoringMetricsPublisher')
  scope: dcr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '3913510d-42f4-4e42-8a64-420c390055eb') // Monitoring Metrics Publisher Role ID
    principalId: criblAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}

output dcrId string = dcr.id
output dcrImmutableId string = dcr.properties.immutableId
output streamName string = 'Custom-CriblCEF'