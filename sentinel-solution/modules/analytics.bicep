// modules/analytics.bicep
param workspaceResourceId string

// Reference the existing workspace
resource workspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' existing = {
  name: split(workspaceResourceId, '/')[8]
}

// Define the Correlated Alert Rule as a child resource
resource falcoSuricataRule 'Microsoft.SecurityInsights/alertRules@2022-11-01-preview' = {
  name: 'Falco-Suricata-Fusion'
  scope: workspace
  kind: 'Scheduled'
  properties: {
    displayName: 'Critical: Runtime Process and Network Beacon Correlation'
    description: 'Identifies a compromised host by correlating Falco runtime alerts with Suricata network signatures.'
    severity: 'High'
    enabled: true
    query: '''
      let TimeWindow = 10m;
      let FalcoEvents = CriblCEF_CL
        | where DeviceVendor == "Falco"
        | where Severity in ("High", "Critical")
        | project TimeGenerated, SourceIP, DestinationIP, DeviceProduct, Severity;
      let SuricataEvents = CriblCEF_CL
        | where DeviceVendor == "Suricata"
        | where Severity in ("High", "Critical")
        | project TimeGenerated, SourceIP, DestinationIP, DeviceProduct, Severity;
      FalcoEvents
        | join kind=inner (
            SuricataEvents
        ) on SourceIP
        | where abs(datetime_diff('minute', TimeGenerated, TimeGenerated1)) < 10
    '''
    queryFrequency: 'PT15M' // Runs every 15 minutes
    queryPeriod: 'PT15M'
    triggerOperator: 'GreaterThan'
    triggerThreshold: 0
    suppressionDuration: 'PT1H'
    suppressionEnabled: false
    incidentConfiguration: {
      createIncident: true
      groupingConfiguration: {
        enabled: true
        matchingMethod: 'AllEntities'
        lookbackDuration: 'PT1H'
        groupByEntities: ['Host']
        reopenClosedIncident: false
      }
    }
  }
}