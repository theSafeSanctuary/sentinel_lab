param location string
param dceName string

resource dce 'Microsoft.Insights/dataCollectionEndpoints@2021-09-01-preview' = {
  name: dceName
  location: location
  kind: 'Linux'
  properties: {
    description: 'Public ingress for Cribl Stream'
    networkAcls: { publicNetworkAccess: 'Enabled' }
  }
}

output dceId string = dce.id
output logsIngestionUrl string = dce.properties.logsIngestion.endpoint