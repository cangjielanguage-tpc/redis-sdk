/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

from std import convert.Parsable
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*
from std import console.Console
from hyperion import hyperion.logadapter.*
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.*
from redis_sdk_test_utils import utils.CachedLogEntriesOutputStream

/**
 * 测试ClusterInfoCache的延迟关闭
 * 前提条件：需要手动启动集群模式的集群，并修改init方法中的IP地址和端口为集群实例的
 */
@Test
public class ClusterInfoCacheCloseTest {
    private let clusterConfig1: ClusterRedisClientConfig
    private let clusterConfig2: ClusterRedisClientConfig
    private let cachedLogStream = CachedLogEntriesOutputStream(Console.stdOut)

    public init() {
        LoggerFactory.setLevel(LogLevel.DEBUG)
        LoggerFactory.setOutputStream(cachedLogStream)

        clusterConfig1 = ClusterRedisClientConfig()
        clusterConfig1.addClusterHostAndPort("127.0.0.1", 7080)
        clusterConfig1.addClusterHostAndPort("127.0.0.1", 7081)
        clusterConfig1.addClusterHostAndPort("127.0.0.1", 7082)
        clusterConfig1.sendBufferSize = 32768
        clusterConfig1.password = "mypassword".toArray()
        // 设置ClusterInfoCache不再使用后，延迟15秒关闭ClusterInfoCache
        clusterConfig1.closeClusterInfoCacheDelayDuration = Duration.second * 15

        clusterConfig2 = clusterConfig1.clone()
        clusterConfig2.sendBufferSize = 65536
    }

    /**
       测试延迟ClusterInfoCache的关闭
     */
    @TestCase
    public func testClusterInfoCacheClose() {
        let cleanEnvRedisClient = ClusterRedisClientBuilder.builder(clusterConfig2).build()
        let cluster_cache_info_close_test_key = "cluster_cache_info_close_key"
        let cluster_cache_info_close_test_value = "cluster_cache_info_close_test_value"
        try {
            let redisClient = ClusterRedisClientBuilder.builder(clusterConfig1).build()
            let redisClient2 = ClusterRedisClientBuilder.builder(clusterConfig1).build()
            let redisClient3 = ClusterRedisClientBuilder.builder(clusterConfig1).build()

            println("SET ${cluster_cache_info_close_test_key} ${cluster_cache_info_close_test_value}")
            var status = redisClient.set(cluster_cache_info_close_test_key, cluster_cache_info_close_test_value)
            println(status)

            println("GET ${cluster_cache_info_close_test_key}")
            var value = redisClient2.get(cluster_cache_info_close_test_key)
            println(value)

            value = redisClient3.get(cluster_cache_info_close_test_key)
            redisClient.close()
            redisClient2.close()
            redisClient3.close()

            sleep(Duration.second * 10)

            // 检查是否有创建CloseClusterInfoCacheTask的日志
            let hasCreateCloseTaskLog = cachedLogStream.hasLogEntry(
                "ClusterInfoCache::removeClusterConnectionProvider, create CloseClusterInfoCacheTask for ClusterInfoCache"
            )
            cachedLogStream.clear()
            @Assert(hasCreateCloseTaskLog)

            let redisClient4 = ClusterRedisClientBuilder.builder(clusterConfig1).build()
            sleep(Duration.second * 10)
            // 检查是否有取消CloseClusterInfoCacheTask的日志
            let hasAbandonCloseTaskLog = cachedLogStream.hasLogEntry(
                "ClusterInfoCache::close, abandon CloseClusterInfoCacheTask")
            cachedLogStream.clear()
            @Assert(hasAbandonCloseTaskLog)

            redisClient4.close()

            // 查看是否有关闭ClusterInfoCache的日志
            sleep(Duration.second * 20)
            let execCloseTaskLog = cachedLogStream.hasLogEntry("ClusterInfoCache::close, close ClusterInfoCache")
            cachedLogStream.clear()
            @Assert(execCloseTaskLog)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            cleanEnvRedisClient.del(cluster_cache_info_close_test_key)
            cleanEnvRedisClient.close()
        }

        sleep(Duration.second * 3)
        // 检查是否有创建CloseClusterInfoCacheTask的日志
        let hasCreateCloseTaskLog = cachedLogStream.hasLogEntry(
            "ClusterInfoCache::removeClusterConnectionProvider, create CloseClusterInfoCacheTask for ClusterInfoCache")
        cachedLogStream.clear()
        @Assert(hasCreateCloseTaskLog)

        sleep(Duration.second * 15)
        // 查看是否有关闭ClusterInfoCache的日志
        let execCloseTaskLog = cachedLogStream.hasLogEntry("ClusterInfoCache::close, close ClusterInfoCache")
        cachedLogStream.clear()
        @Assert(execCloseTaskLog)
    }
}
