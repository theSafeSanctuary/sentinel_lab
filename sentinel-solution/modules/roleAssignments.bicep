// modules/roleAssignments.bicep
param workspaceId string
param dcrId string
param criblAppPrincipalId string

// Reference existing resources
resource workspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' existing = {
  name: split(workspaceId, '/')[8]
}

resource dcr 'Microsoft.Insights/dataCollectionRules@2021-09-01-preview' existing = {
  name: split(dcrId, '/')[8]
}

// Workspace: Log Analytics Contributor
resource raWorkspace 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(workspaceId, criblAppPrincipalId, 'LogAnalyticsContributor')
  scope: workspace
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '92aaf0da-9dab-42b6-94a3-d43ce8d16293')
    principalId: criblAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}

// DCR: Monitoring Metrics Publisher
resource raDcrMetrics 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(dcrId, criblAppPrincipalId, 'MonitoringMetricsPublisher')
  scope: dcr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '3913510d-42f4-4e42-8a64-420c390055eb')
    principalId: criblAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}
