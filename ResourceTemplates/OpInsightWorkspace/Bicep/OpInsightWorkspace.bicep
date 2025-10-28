param opInsightWorkspaces array

module opInsightWorkspace 'ts/modules:ms.operationalinsights.workspaces:0.4.2248' = [
  for ow in opInsightWorkspaces : {
    name: '${ow.name}-Deploy'
    params: {
      name: ow.name
      dailyQuotaGb: ow.dailyQuotaGb
      dataRetention: ow.dataRetention

    }
  }
]
