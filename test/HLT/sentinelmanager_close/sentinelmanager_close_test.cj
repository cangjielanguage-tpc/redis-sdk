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
 * 测试SentinelManager的延迟关闭
 * 前提条件：需要手动启动哨兵模式的集群，并修改init方法中的IP地址和端口为哨兵实例的
 */
@Test
public class SentinelManagerCloseTest {
    private let masterName = "mymaster"
    private let sentinelConfig1: SentinelRedisClientConfig
    private let sentinelConfig2: SentinelRedisClientConfig
    private let cachedLogStream = CachedLogEntriesOutputStream(Console.stdOut)

    public init() {
        LoggerFactory.setLevel(LogLevel.DEBUG)
        LoggerFactory.setOutputStream(cachedLogStream)

        sentinelConfig1 = SentinelRedisClientConfig(masterName)
        sentinelConfig1.addSentinelHostAndPort("127.0.0.1", 26379)
        sentinelConfig1.addSentinelHostAndPort("127.0.0.1", 26380)
        sentinelConfig1.addSentinelHostAndPort("127.0.0.1", 26381)
        sentinelConfig1.sendBufferSize = 32768
        sentinelConfig1.password = "mypassword".toArray()
        // 设置SentinelManager不再使用后，延迟15秒关闭SetninelManager
        sentinelConfig1.closeSentinelManagerDelayDuration = Duration.second * 15

        sentinelConfig2 = sentinelConfig1.clone()
        sentinelConfig2.sendBufferSize = 65536
    }

    /**
       测试延迟SentinelManager的关闭
     */
    @TestCase
    public func testSentinelManagerClose() {
        let cleanEnvRedisClient = SentinelRedisClientBuilder.builder(sentinelConfig2).build()
        let sentinel_manager_close_test_key = "sentinel_manager_close_key"
        let sentinel_manager_close_test_value = "sentinel_manager_close_test_value"
        try {
            let redisClient = SentinelRedisClientBuilder.builder(sentinelConfig1).build()
            let redisClient2 = SentinelRedisClientBuilder.builder(sentinelConfig1).build()
            let redisClient3 = SentinelRedisClientBuilder.builder(sentinelConfig1).build()

            println("SET ${sentinel_manager_close_test_key} ${sentinel_manager_close_test_value}")
            var status = redisClient.set(sentinel_manager_close_test_key, sentinel_manager_close_test_value)
            println(status)

            println("GET ${sentinel_manager_close_test_key}")
            var value = redisClient2.get(sentinel_manager_close_test_key)
            println(value)

            value = redisClient3.get(sentinel_manager_close_test_key)
            redisClient.close()
            redisClient2.close()
            redisClient3.close()

            sleep(Duration.second * 10)

            // 检查是否有创建CloseSentinelManagerTask的日志
            let hasCreateCloseTaskLog = cachedLogStream.hasLogEntry(
                "SentinelManager::removeMasterProvider, create CloseSentinelManagerTask for SentinelManager")
            cachedLogStream.clear()
            @Assert(hasCreateCloseTaskLog)

            let redisClient4 = SentinelRedisClientBuilder.builder(sentinelConfig1).build()
            sleep(Duration.second * 10)
            // 检查是否有取消CloseSentinelManagerTask的日志
            let hasAbandonCloseTaskLog = cachedLogStream.hasLogEntry(
                "SentinelManager::close, abandon CloseSentinelManagerTask")
            cachedLogStream.clear()
            @Assert(hasAbandonCloseTaskLog)

            redisClient4.close()

            // 查看是否有关闭SentinelManager的日志
            sleep(Duration.second * 20)
            let execCloseTaskLog = cachedLogStream.hasLogEntry("SentinelManager::close, close SentinelManager")
            cachedLogStream.clear()
            @Assert(execCloseTaskLog)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            cleanEnvRedisClient.del(sentinel_manager_close_test_key)
            cleanEnvRedisClient.close()
        }

        sleep(Duration.second * 3)
        // 检查是否有创建CloseSentinelManagerTask的日志
        let hasCreateCloseTaskLog = cachedLogStream.hasLogEntry(
            "SentinelManager::removeMasterProvider, create CloseSentinelManagerTask for SentinelManager")
        cachedLogStream.clear()
        @Assert(hasCreateCloseTaskLog)

        sleep(Duration.second * 15)
        // 查看是否有关闭SentinelManager的日志
        let execCloseTaskLog = cachedLogStream.hasLogEntry("SentinelManager::close, close SentinelManager")
        cachedLogStream.clear()
        @Assert(execCloseTaskLog)
    }
}
