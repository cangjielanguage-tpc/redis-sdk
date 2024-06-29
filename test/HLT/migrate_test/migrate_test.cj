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
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.RedisClient
from redis_sdk import redis.client.RedisClientBuilder
from redis_sdk_test_utils import utils.TestUtils

/**
 * 测试不带认证的MIGRATE命令
 * 前提条件：需要手动启动不带认证的destHost和destPort对应的Redis服务
 */
@Test
public class MigrateCommandTests {
    private var redisClient: ?RedisClient = None<RedisClient>
    private var migrateDestClient: ?RedisClient = None<RedisClient>

    let destHost = "127.0.0.1"
    let destPort: UInt16 = 6380

    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
        migrateDestClient = RedisClientBuilder.buildRedisClient(destHost, destPort)
    }

    /**
     * 测试Migrate命令
     *
     * 前提条件：需要手动启动不带认证的destHost和destPort对应的Redis服务
     */
    @TestCase
    public func testMigrate() {
        let client = redisClient.getOrThrow()
        let destClient = migrateDestClient.getOrThrow()
        let testMigrateKey1 = "testMigrateKey1"
        let testMigrateValue1 = "testMigrateValue1"
        let timeout = 3000
        try {
            println("SET ${testMigrateKey1} ${testMigrateValue1}")
            var status = client.set(testMigrateKey1, testMigrateValue1)
            println(status)

            println("MIGRATE ${destHost} ${destPort} ${testMigrateKey1} 0 ${timeout}")
            let result = client.migrate(destHost, Int64(destPort), testMigrateKey1, timeout)
            println(result)

            var keySets = client.keys("*")
            println(keySets)
            @Assert(!keySets.contains(testMigrateKey1))

            try {
                println("GET ${testMigrateKey1} on ${destHost}:${destPort}")
                let result = destClient.get(testMigrateKey1)
                println(result)
                @Assert(result, testMigrateValue1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testMigrateKey1)
            TestUtils.deleteKey(destClient, testMigrateKey1)
        }
    }

    /**
     * 测试Migrate命令
     *
     * 前提条件：需要手动启动不带认证的destHost和destPort对应的Redis服务
     */
    @TestCase
    public func testMigrateToDB() {
        let client = redisClient.getOrThrow()
        let destClient = migrateDestClient.getOrThrow()
        let testMigrateKey1 = "testMigrateKey1"
        let testMigrateValue1 = "testMigrateValue1"
        let destDb = 3
        let timeout = 3000
        try {
            println("SET ${testMigrateKey1} ${testMigrateValue1}")
            var status = client.set(testMigrateKey1, testMigrateValue1)
            println(status)

            println("MIGRATE ${destHost} ${destPort} ${testMigrateKey1} ${destDb} ${timeout}")
            let result = client.migrate(destHost, Int64(destPort), testMigrateKey1, destDb, timeout)
            println(result)

            var keySets = client.keys("*")
            println(keySets)
            @Assert(!keySets.contains(testMigrateKey1))

            try {
                println("SELECT ${destDb} on ${destHost}:${destPort}")
                var selectResult = destClient.select(destDb)
                println(selectResult)

                println("GET ${testMigrateKey1} on DB ${destDb} of ${destHost}:${destPort}")
                let result = destClient.get(testMigrateKey1)
                println(result)
                @Assert(result, testMigrateValue1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testMigrateKey1)

            try {
                println("SELECT ${destDb} on ${destHost}:${destPort}")
                var selectResult = destClient.select(destDb)
                println(selectResult)

                TestUtils.deleteKey(destClient, testMigrateKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                println("SELECT 0 on ${destHost}:${destPort}")
                var selectResult = destClient.select(0)
                println(selectResult)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    /**
     * 测试Migrate命令
     *
     * 前提条件：需要手动启动不带认证的destHost和destPort对应的Redis服务
     */
    @TestCase
    public func testMigrateWithCopyOrReplaceParams() {
        let client = redisClient.getOrThrow()
        let destClient = migrateDestClient.getOrThrow()
        let testMigrateKey1 = "testMigrateKey1"
        let testMigrateValue1 = "testMigrateValue1"
        let testMigrateKey2 = "testMigrateKey2"
        let testMigrateValue2 = "testMigrateValue2"
        let testMigrateKey3 = "testMigrateKey3"
        let testMigrateValue3 = "testMigrateValue3"
        let timeout = 3000
        try {
            println(
                "MSET ${testMigrateKey1} ${testMigrateValue1} ${testMigrateKey2} ${testMigrateValue2} ${testMigrateKey3} ${testMigrateValue3}"
            )
            var status = client.mset(
                testMigrateKey1,
                testMigrateValue1,
                testMigrateKey2,
                testMigrateValue2,
                testMigrateKey3,
                testMigrateValue3
            )
            println(status)

            println("MIGRATE ${destHost} ${destPort} \"\" 0  ${timeout} COPY KEYS ${testMigrateKey1}")
            var result = client.migrate(destHost, Int64(destPort), timeout, MigrateParams().copy(), testMigrateKey1)
            println(result)

            println(
                "MIGRATE ${destHost} ${destPort} \"\" 0  ${timeout} COPY KEYS ${testMigrateKey2} ${testMigrateKey3}")
            result = client.migrate(
                destHost,
                Int64(destPort),
                timeout,
                MigrateParams().copy(),
                testMigrateKey2,
                testMigrateKey3
            )
            println(result)

            var keySets = client.keys("testMigrateKey*")
            println(keySets)
            @Assert(keySets.contains(testMigrateKey1))
            @Assert(keySets.contains(testMigrateKey2))

            println("MIGRATE ${destHost} ${destPort} \"\" 0  ${timeout} REPLACE KEYS ${testMigrateKey1}")
            result = client.migrate(destHost, Int64(destPort), timeout, MigrateParams().replace(), testMigrateKey1)
            println(result)

            println(
                "MIGRATE ${destHost} ${destPort} \"\" 0  ${timeout} REPLACE KEYS ${testMigrateKey2} ${testMigrateKey3}")
            result = client.migrate(
                destHost,
                Int64(destPort),
                timeout,
                MigrateParams().replace(),
                testMigrateKey2,
                testMigrateKey3
            )
            println(result)

            keySets = client.keys("testMigrateKey*")
            println(keySets)
            @Assert(keySets.isEmpty())

            try {
                println("GET ${testMigrateKey1}")
                var result = destClient.get(testMigrateKey1)
                println(result)
                @Assert(result, testMigrateValue1)

                println("GET ${testMigrateKey2}")
                result = destClient.get(testMigrateKey2)
                println(result)
                @Assert(result, testMigrateValue2)

                println("GET ${testMigrateKey3}")
                result = destClient.get(testMigrateKey3)
                println(result)
                @Assert(result, testMigrateValue3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                TestUtils.deleteKey(client, testMigrateKey1)
                TestUtils.deleteKey(client, testMigrateKey2)
                TestUtils.deleteKey(client, testMigrateKey3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                TestUtils.deleteKey(destClient, testMigrateKey1)
                TestUtils.deleteKey(destClient, testMigrateKey2)
                TestUtils.deleteKey(destClient, testMigrateKey3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    /**
     * 测试Migrate命令
     *
     * 前提条件：需要手动启动不带认证的destHost和destPort对应的Redis服务
     */
    @TestCase
    public func testMigrateToDBWithCopyOrReplaceParams() {
        let client = redisClient.getOrThrow()
        let destClient = migrateDestClient.getOrThrow()
        let testMigrateKey1 = "testMigrateKey1"
        let testMigrateValue1 = "testMigrateValue1"
        let testMigrateKey2 = "testMigrateKey2"
        let testMigrateValue2 = "testMigrateValue2"
        let testMigrateKey3 = "testMigrateKey3"
        let testMigrateValue3 = "testMigrateValue3"
        let timeout = 3000
        let destDb = 3
        try {
            println(
                "MSET ${testMigrateKey1} ${testMigrateValue1} ${testMigrateKey2} ${testMigrateValue2} ${testMigrateKey3} ${testMigrateValue3}"
            )
            var status = client.mset(
                testMigrateKey1,
                testMigrateValue1,
                testMigrateKey2,
                testMigrateValue2,
                testMigrateKey3,
                testMigrateValue3
            )
            println(status)

            println("MIGRATE ${destHost} ${destPort} \"\" ${destDb}  ${timeout} COPY KEYS ${testMigrateKey1}")
            var result = client.migrate(
                destHost,
                Int64(destPort),
                destDb,
                timeout,
                MigrateParams().copy(),
                testMigrateKey1
            )
            println(result)

            println(
                "MIGRATE ${destHost} ${destPort} \"\" ${destDb}  ${timeout} COPY KEYS ${testMigrateKey2} ${testMigrateKey3}"
            )
            result = client.migrate(
                destHost,
                Int64(destPort),
                destDb,
                timeout,
                MigrateParams().copy(),
                testMigrateKey2,
                testMigrateKey3
            )
            println(result)

            var keySets = client.keys("testMigrateKey*")
            println(keySets)
            @Assert(keySets.contains(testMigrateKey1))
            @Assert(keySets.contains(testMigrateKey2))

            println("MIGRATE ${destHost} ${destPort} \"\" ${destDb}  ${timeout} REPLACE KEYS ${testMigrateKey1}")
            result = client.migrate(
                destHost,
                Int64(destPort),
                destDb,
                timeout,
                MigrateParams().replace(),
                testMigrateKey1
            )
            println(result)

            println(
                "MIGRATE ${destHost} ${destPort} \"\" ${destDb}  ${timeout} REPLACE KEYS ${testMigrateKey2} ${testMigrateKey3}"
            )
            result = client.migrate(
                destHost,
                Int64(destPort),
                destDb,
                timeout,
                MigrateParams().replace(),
                testMigrateKey2,
                testMigrateKey3
            )
            println(result)

            keySets = client.keys("testMigrateKey*")
            println(keySets)
            @Assert(keySets.isEmpty())

            try {
                println("SELECT ${destDb} on ${destHost}: ${destPort}")
                var selectResult = destClient.select(destDb)
                println(selectResult)

                println("GET ${testMigrateKey1}")
                var result = destClient.get(testMigrateKey1)
                println(result)
                @Assert(result, testMigrateValue1)

                println("GET ${testMigrateKey2}")
                result = destClient.get(testMigrateKey2)
                println(result)
                @Assert(result, testMigrateValue2)

                println("GET ${testMigrateKey3}")
                result = destClient.get(testMigrateKey3)
                println(result)
                @Assert(result, testMigrateValue3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            TestUtils.deleteKey(destClient, testMigrateKey1)
            TestUtils.deleteKey(destClient, testMigrateKey2)
            TestUtils.deleteKey(destClient, testMigrateKey3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testMigrateKey1)
            TestUtils.deleteKey(client, testMigrateKey2)
            TestUtils.deleteKey(client, testMigrateKey3)

            try {
                println("SELECT 0 on ${destHost}: ${destPort}")
                var selectResult = destClient.select(0)
                println(selectResult)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }
}
