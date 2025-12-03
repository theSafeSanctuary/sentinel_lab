// main.bicep
targetScope = 'resourceGroup'

param location string = resourceGroup().location
param prefix string = 'sentinel-siem'
param criblAppPrincipalId string = ''

module law 'modules/law.bicep' = {
  name: 'deploy-law'
  params: {
    location: location
    workspaceName: '${prefix}-law'
  }
}

module dce 'modules/dce.bicep' = {
  name: 'deploy-dce'
  params: {
    location: location
    dceName: '${prefix}-dce'
  }
}

module dcr 'modules/dcr.bicep' = {
  name: 'deploy-dcr'
  params: {
    location: location
    dcrName: '${prefix}-dcr'
    workspaceResourceId: law.outputs.workspaceResourceId
    dceId: dce.outputs.dceId
  }
}

module analytics 'modules/analytics.bicep' = {
  name: 'deploy-analytics'
  params: {
    workspaceResourceId: law.outputs.workspaceResourceId
  }
}

module roleAssignments 'modules/roleAssignments.bicep' = if (!empty(criblAppPrincipalId)) {
  name: 'deploy-role-assignments'
  params: {
    workspaceId: law.outputs.workspaceId
    dcrId: dcr.outputs.dcrId
    criblAppPrincipalId: criblAppPrincipalId
  }
}

output criblDceUrl string = dce.outputs.logsIngestionUrl
output criblDcrImmutableId string = dcr.outputs.dcrImmutableId
output criblStreamName string = dcr.outputs.streamName