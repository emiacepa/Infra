using './../automationAccount.bicep'

param automationAccounts = [
  {
    name: readEnvironmentVariable('AAName', '__null__')
    runbooks: json(readEnvironmentVariable('AARunbooks', '[]'))
    vars: json(''readEnvironmentVariable('AAVariables', '__null__')'')
  }
]

