param CacheForRedis array
module redisCache 'ts/modules:ms.cache.redis:0.5.0' = [
  for rc in CacheForRedis: {
    name: '${rc.name}-Deploy'
    params: {
      name: '${rc.name}'
      redisVersion: '6'
      skuName: rc.SkuName
      capacity: rc.capacity
      enableNonSslPort: rc.enableNonSslPort
      minimumTlsVersion: '1.2'
      publicNetworkAccess: 'Enabled'
      redisConfiguration: rc.redisConfiguration
    }
  }
]
