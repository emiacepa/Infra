using './../opInsightWorkspace.bicep'

param opInsightWorkspaces = [
  {
    name: readEnvironmentVariable('SecondarylogAnalyticsWorkspaceName', '__null__')
    dailyQuotaGb: int(readEnvironmentVariable('logAnalyticsDailyQuotaGb', '0'))
    dataRetention: int(readEnvironmentVariable('logAnalyticsDataRetentionDays', '0'))
  }
]
