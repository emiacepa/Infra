using './../CacheForRedis.bicep'

param CacheForRedis = [
  {
    name: readEnvironmentVariable('CacheForRedisName', '__null__')
    enableNonSslPort: bool(readEnvironmentVariable('CacheForRedisEnableNonSslPort', 'false'))
    capacity: 0
    SkuName: readEnvironmentVariable('CacheForRedisSkuName', '__null__')
    redisConfiguration: {
      'maxfragmentationmemory-reserved': int(readEnvironmentVariable('CacheForRedisMaxFragmentationMemory', '0'))
      'maxmemory-delta': int(readEnvironmentVariable('CacheForRedisMaxmemoryDelta', '0'))
      'maxmemory-policy': 'volatile-lru'
      // 'maxmemory-reserved': readEnvironmentVariable('CacheForRedisMaxMemory', '__null__')
    }
  }
]
