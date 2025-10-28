// This template defines autoscale settings for different environments with configurable scale settings
// The api version used is not in the docs, but its the one used in the portal - CHG 15/03/2024

@description('Name for the app hosting plan')
param hostingPlanName string

@description('The location of the resource group')
param location string = resourceGroup().location

@description('Scale settings object containing thresholds, cooldowns and timewindows')
param scaleSettings object = {
  memoryOutThreshold: 80
  memoryInThreshold: 60
  cpuOutThreshold: 70
  cpuInThreshold: 30
  scaleOutCooldown: 'PT5M'
  scaleInCooldown: 'PT10M'
  scaleOutTimeWindow: 'PT5M'
  scaleInTimeWindow: 'PT10M'
}

@description('Environment for autoscale settings')
param autoScaleEnv string = 'Default'

@description('Enable autoscaling. If false, uses manual scaling with manualInstanceCount')
param enableAutoScale bool = true

@description('Manual instance count when autoscaling is disabled')
param manualInstanceCount int = 1

@description('Name of the app service')
param appServiceName string

@description('Production environment settings')
param prodMinDefaultInstanceCount int
param prodMaxInstanceCount int
param prodDailyScaleDefaultInstanceCount int
param prodDailyScaleStartHour int = 6
param prodDailyScaleEndHour int = 21

@description('Test environment settings')
param testMinDefaultInstanceCount int
param testMaxInstanceCount int
param testDailyScaleDefaultInstanceCount int
param testNightlyScaleStartHour int = 17
param testShutdownHour int = 3
param testShutdownInstanceCount int = 1

@description('Default environment settings')
param defaultMinDefaultInstanceCount int
param defaultMaxInstanceCount int
param defaultNightScaleStartHour int = 2
param defaultNightlyScaleStartHour int = 19
param defaultNightlyScaleInstanceCount int = 1

@description('Schedule settings')
param scheduleTimeZone string = 'W. Europe Standard Time'
param scheduleWeekdays array = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday']
param scheduleAllDays array = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']

@description('SKU code for the hosting plan')
param skuCode string

var autoscaleName = hostingPlanName

resource appService 'Microsoft.Web/sites@2024-04-01' existing = {
  name: appServiceName
}

resource symbolicname 'Microsoft.Web/sites/config@2024-04-01' = {
  name: 'web'
  parent: appService
  kind: 'string'
  properties: {
    http20Enabled: true
  }
}

// Production environment autoscale settings
// This api version is not in the docs, but its the one used in the portal - CHG 15/03/2024
#disable-next-line BCP081
resource hostingPlanProd 'microsoft.insights/autoscalesettings@2023-01-01-preview' = if (enableAutoScale && (autoScaleEnv == 'PRD') && (skuCode != 'Y1')) {
  name: autoscaleName
  location: location
  tags: {
    displayName: 'WebserverAutoScaleSettings'
    'hidden-link:${resourceId(resourceGroup().name,'Microsoft.Web/serverfarms',hostingPlanName)}': 'Resource'
  }
  properties: {
    profiles: [
      {
        name: 'Daily scale'
        capacity: {
          minimum: string(prodMinDefaultInstanceCount)
          maximum: string(prodMaxInstanceCount)
          default: string(prodMinDefaultInstanceCount)
        }
        rules: []
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: scheduleAllDays
            hours: [prodDailyScaleStartHour]
            minutes: [0]
          }
        }
      }
      {
        name: '{"name":"Default","for":"Daily scale"}'
        capacity: {
          minimum: string(prodMinDefaultInstanceCount)
          maximum: string(prodMaxInstanceCount)
          default: string(prodDailyScaleDefaultInstanceCount)
        }
        rules: [
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
        ]
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: scheduleAllDays
            hours: [prodDailyScaleEndHour]
            minutes: [0]
          }
        }
      }
    ]
    enabled: true
    name: autoscaleName
    targetResourceUri: resourceId(
      resourceGroup().name,
      'Microsoft.Web/serverfarms',
      hostingPlanName
    )
    notifications: []
    predictiveAutoscalePolicy: {
      scaleMode: 'Disabled'
    }
  }
}

// Test environment autoscale settings
// This api version is not in the docs, but its the one used in the portal - CHG 15/03/2024
#disable-next-line BCP081
resource hostingPlanTest 'microsoft.insights/autoscalesettings@2023-01-01-preview' = if (enableAutoScale && (autoScaleEnv == 'TST') && (skuCode != 'Y1')) {
  name: autoscaleName
  location: location
  tags: {
    displayName: 'WebserverAutoScaleSettings'
    'hidden-link:${resourceId(resourceGroup().name,'Microsoft.Web/serverfarms',hostingPlanName)}': 'Resource'
  }
  properties: {
    profiles: [
      {
        name: 'Nightly scale'
        capacity: {
          minimum: string(testDailyScaleDefaultInstanceCount)
          maximum: string(testMaxInstanceCount)
          default: string(testDailyScaleDefaultInstanceCount)
        }
        rules: []
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: scheduleWeekdays
            hours: [testNightlyScaleStartHour]
            minutes: [0]
          }
        }
      }
      {
        name: 'Shutdown on Saturday'
        capacity: {
          minimum: string(testShutdownInstanceCount)
          maximum: string(testMaxInstanceCount)
          default: string(testShutdownInstanceCount)
        }
        rules: []
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: ['Saturday']
            hours: [testShutdownHour]
            minutes: [0]
          }
        }
      }
      {
        name: '{"name":"Default","for":"Nightly scale"}'
        capacity: {
          minimum: string(testMinDefaultInstanceCount)
          maximum: string(testMaxInstanceCount)
          default: string(testMinDefaultInstanceCount)
        }
        rules: [
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: ''
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
        ]
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: scheduleWeekdays
            hours: [defaultNightScaleStartHour]
            minutes: [59]
          }
        }
      }
    ]
    enabled: true
    name: autoscaleName
    targetResourceUri: resourceId(
      resourceGroup().name,
      'Microsoft.Web/serverfarms',
      hostingPlanName
    )
    notifications: []
    predictiveAutoscalePolicy: {
      scaleMode: 'Disabled'
    }
  }
}

// Default environment autoscale settings (DEV, UAT, etc.)
// This api version is not in the docs, but its the one used in the portal - CHG 15/03/2024
#disable-next-line BCP081
resource hostingPlanDefault 'microsoft.insights/autoscalesettings@2023-01-01-preview' = if (enableAutoScale && (autoScaleEnv != 'TST') && (autoScaleEnv != 'PRD') && (skuCode != 'Y1')) {
  name: autoscaleName
  location: location
  tags: {
    displayName: 'WebserverAutoScaleSettings'
    'hidden-link:${resourceId(resourceGroup().name,'Microsoft.Web/serverfarms',hostingPlanName)}': 'Resource'
  }
  properties: {
    profiles: [
      {
        name: 'Nightly scale to 1 instance'
        capacity: {
          minimum: string(defaultNightlyScaleInstanceCount)
          maximum: string(defaultNightlyScaleInstanceCount)
          default: string(defaultNightlyScaleInstanceCount)
        }
        rules: []
        recurrence: {
          frequency: 'Week'
          schedule: {
            timeZone: scheduleTimeZone
            days: scheduleAllDays
            hours: [defaultNightlyScaleStartHour]
            minutes: [0]
          }
        }
      }
      {
        name: 'Default'
        capacity: {
          minimum: string(defaultMinDefaultInstanceCount)
          maximum: string(defaultMaxInstanceCount)
          default: string(defaultMinDefaultInstanceCount)
        }
        rules: [
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(resourceGroup().name, 'Microsoft.Web/serverfarms', hostingPlanName)
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.cpuInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleOutCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'GreaterThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryOutThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleOutTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
          {
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: scaleSettings.scaleInCooldown
            }
            metricTrigger: {
              metricName: 'MemoryPercentage'
              metricNamespace: 'microsoft.web/serverfarms'
              metricResourceUri: resourceId(
                resourceGroup().name,
                'Microsoft.Web/serverfarms',
                hostingPlanName
              )
              operator: 'LessThan'
              statistic: 'Average'
              threshold: scaleSettings.memoryInThreshold
              timeAggregation: 'Average'
              timeGrain: 'PT1M'
              timeWindow: scaleSettings.scaleInTimeWindow
              dimensions: []
              dividePerInstance: false
            }
          }
        ]
      }
    ]
    enabled: true
    name: autoscaleName
    targetResourceUri: resourceId(
      resourceGroup().name,
      'Microsoft.Web/serverfarms',
      hostingPlanName
    )
    notifications: []
    predictiveAutoscalePolicy: {
      scaleMode: 'Disabled'
    }
  }
}

// Manual scaling configuration when autoscaling is disabled
// This creates a fixed instance count autoscale profile with no rules
// The key difference is that this is ALWAYS deployed when enableAutoScale is false,
// which ensures it overwrites any previous autoscale configuration
#disable-next-line BCP081
resource hostingPlanManual 'microsoft.insights/autoscalesettings@2023-01-01-preview' = if (!enableAutoScale && (skuCode != 'Y1')) {
  name: autoscaleName
  location: location
  tags: {
    displayName: 'WebserverManualScaleSettings'
    'hidden-link:${resourceId(resourceGroup().name,'Microsoft.Web/serverfarms',hostingPlanName)}': 'Resource'
  }
  properties: {
    profiles: [
      {
        name: 'Manual Scale - Fixed Capacity'
        capacity: {
          minimum: string(manualInstanceCount)
          maximum: string(manualInstanceCount)
          default: string(manualInstanceCount)
        }
        rules: []
      }
    ]
    enabled: true
    name: autoscaleName
    targetResourceUri: resourceId(
      resourceGroup().name,
      'Microsoft.Web/serverfarms',
      hostingPlanName
    )
    notifications: []
    predictiveAutoscalePolicy: {
      scaleMode: 'Disabled'
    }
  }
}
