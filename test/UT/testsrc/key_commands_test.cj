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

package redis_client_unit_test

import std.unittest.testmacro.*

@Test
public class KeyCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>
    private var singleRedisClient: ?RedisClient = None<RedisClient>
    private let BROADCAST_READ_ONLY = "READONLY You can't write against a read only"

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
        singleRedisClient = TestUtils.getRedisClient()
    }

    @TestCase
    public func testExists(): Unit {
        let client = redisClient.getOrThrow()

        let testExistKey1 = "{testExists}Key1"
        let testExistValue1 = "testExistValue1"
        let testExistKey2 = "{testExists}Key2"
        let testExistValue2 = "testExistValue2"
        let testNotExistKey1 = "{testExists}NotExistKey1"
        try {
            TestUtils.deleteKey(client, testNotExistKey1)

            println("SET ${testExistKey1}  ${testExistValue1}")
            var status = client.set(testExistKey1, testExistValue1)
            println(status)

            println("EXIST ${testExistKey1}")
            let exist = client.exists(testExistKey1)
            println(exist)
            @Assert(exist, true)

            println("SET ${testExistKey2}  ${testExistValue2}")
            status = client.set(testExistKey2, testExistValue2)
            println(status)

            println("EXIST ${testExistKey1} ${testExistKey2}")
            var existCount = client.exists(testExistKey1, testExistKey2)
            println(existCount)
            @Assert(existCount, 2)

            println("EXIST ${testExistKey1} ${testExistKey2} ${testNotExistKey1}")
            existCount = client.exists(testExistKey1, testExistKey2, testNotExistKey1)
            println(existCount)
            @Assert(existCount, 2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExistKey1)
            TestUtils.deleteKey(client, testExistKey2)
        }
    }

    @TestCase
    public func testPersistAndTtl(): Unit {
        let client = redisClient.getOrThrow()

        let testPersistKey1 = "testPersistKey1"
        let testPersistValue1 = "testPersistValue1"
        let exTimeout = 300
        let testPersistNotExistKey1 = "testPersistNotExistKey1"
        try {
            TestUtils.deleteKey(client, testPersistNotExistKey1)

            println("PERSIST ${testPersistNotExistKey1}")
            var persistResult = client.persist(testPersistNotExistKey1)
            println(persistResult)
            @Assert(persistResult, 0)

            println("TTL ${testPersistNotExistKey1}")
            var ttl = client.ttl(testPersistNotExistKey1)
            println(ttl)
            @Assert(ttl, -2)

            println("PTTL ${testPersistNotExistKey1}")
            var pttl = client.pttl(testPersistNotExistKey1)
            println(pttl)
            @Assert(pttl, -2)

            println("SET ${testPersistKey1}  ${testPersistValue1} EX ${exTimeout}")
            var status = client.set(testPersistKey1, testPersistValue1, SetParams().ex(exTimeout))
            println(status)

            println("TTL ${testPersistKey1}")
            ttl = client.ttl(testPersistKey1)
            println(ttl)
            @Assert(ttl > 0)

            println("PTTL ${testPersistKey1}")
            pttl = client.pttl(testPersistKey1)
            println(pttl)
            @Assert(pttl > 0)

            println("PERSIST ${testPersistKey1}")
            persistResult = client.persist(testPersistKey1)
            println(persistResult)
            @Assert(persistResult, 1)

            println("TTL ${testPersistKey1}")
            ttl = client.ttl(testPersistKey1)
            println(ttl)
            @Assert(ttl, -1)

            println("PTTL ${testPersistKey1}")
            pttl = client.pttl(testPersistKey1)
            println(pttl)
            @Assert(pttl, -1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPersistKey1)
        }
    }

    @TestCase
    public func testType(): Unit {
        let client = redisClient.getOrThrow()

        let testStingTypeKey1 = "testStingTypeKey1"
        let testStringTypeValue1 = "testStringTypeValue1"
        let testHashTypeKey1 = "testHashTypeKey1"
        let testHashTypeFiled1 = "testHashTypeFiled1"
        let testHashTypeFiledValue1 = "testHashTypeFiledValue1"
        let testNotExistTypeKey1 = "testNotExistTypeKey1"
        try {
            TestUtils.deleteKey(client, testNotExistTypeKey1)

            println("TYPE ${testNotExistTypeKey1}")
            var typeResult = client.Type(testNotExistTypeKey1)
            println(typeResult)
            @Assert(typeResult, "none")

            println("SET ${testStingTypeKey1}  ${testStringTypeValue1} ")
            var status = client.set(testStingTypeKey1, testStringTypeValue1)
            println(status)

            println("TYPE ${testStingTypeKey1}")
            typeResult = client.Type(testStingTypeKey1)
            println(typeResult)
            @Assert(typeResult, "string")

            println("HSET ${testHashTypeKey1}  ${testHashTypeFiled1}  ${testHashTypeFiledValue1}")
            var hsetResult = client.hset(testHashTypeKey1, testHashTypeFiled1, testHashTypeFiledValue1)
            println(hsetResult)

            println("TYPE ${testHashTypeKey1}")
            typeResult = client.Type(testHashTypeKey1)
            println(typeResult)
            @Assert(typeResult, "hash")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testStingTypeKey1)
            TestUtils.deleteKey(client, testHashTypeKey1)
        }
    }

    @TestCase
    public func testDumpAndRestore(): Unit {
        let client = redisClient.getOrThrow()

        let testDumpStringKey1 = "testDumpStringKey1"
        let testDumpStringValue1 = "testDumpStringValue1"
        let testDumpHashKey1 = "testDumpHashKey1"
        let testDumpHashFiled1 = "testDumpHashFiled1"
        let testDumpHashFiledValue1 = "testDumpHashFiledValue1"
        let testNotExistDumpKey1 = "testNotExistDumpKey1"
        try {
            TestUtils.deleteKey(client, testNotExistDumpKey1)

            println("DUMP ${testNotExistDumpKey1}")
            var dumpResult = client.dump(testNotExistDumpKey1)
            println(dumpResult)
            @Assert(dumpResult, None)

            println("SET ${testDumpStringKey1}  ${testDumpStringValue1} ")
            var status = client.set(testDumpStringKey1, testDumpStringValue1)
            println(status)

            println("DUMP ${testDumpStringKey1}")
            dumpResult = client.dump(testDumpStringKey1)
            println(dumpResult)

            TestUtils.deleteKey(client, testDumpStringKey1)

            println("RESTORE ${testDumpStringKey1} 0 ${dumpResult.getOrThrow()}")
            status = client.restore(testDumpStringKey1, 0, dumpResult.getOrThrow())
            println(status)

            println("GET ${testDumpStringKey1}")
            var getResult = client.get(testDumpStringKey1)
            println(getResult)
            @Assert(getResult, testDumpStringValue1)

            println("HSET ${testDumpHashKey1}  ${testDumpHashFiled1}  ${testDumpHashFiledValue1}")
            var hsetResult = client.hset(testDumpHashKey1, testDumpHashFiled1, testDumpHashFiledValue1)
            println(hsetResult)

            println("DUMP ${testDumpHashKey1}")
            dumpResult = client.dump(testDumpHashKey1)
            println(dumpResult)

            println("RESTORE ${testDumpStringKey1} 0 ${dumpResult.getOrThrow()} REPLACE")
            status = client.restore(testDumpStringKey1, 0, dumpResult.getOrThrow(), RestoreParams().replace())
            println(status)

            println("HGET ${testDumpHashKey1}  ${testDumpHashFiled1} ")
            var hgetResult = client.hget(testDumpHashKey1, testDumpHashFiled1)
            println(hgetResult)
            @Assert(hgetResult, testDumpHashFiledValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testDumpStringKey1)
            TestUtils.deleteKey(client, testDumpHashKey1)
        }
    }

    @TestCase
    public func testRestoreWithTtlAndReplace(): Unit {
        let client = redisClient.getOrThrow()

        let testRestoreStringKey1 = "testRestoreStringKey1"
        let testRestoreStringValue1 = "testRestoreStringValue1"
        let ttlInSeconds = 300
        try {
            println("SET ${testRestoreStringKey1}  ${testRestoreStringValue1} ")
            var status = client.set(testRestoreStringKey1, testRestoreStringValue1)
            println(status)

            println("DUMP ${testRestoreStringKey1}")
            var dumpResult = client.dump(testRestoreStringKey1)
            println(dumpResult)

            println("RESTORE ${testRestoreStringKey1} ${ttlInSeconds * 1000} ${dumpResult.getOrThrow()} REPLACE")
            status = client.restore(
                testRestoreStringKey1,
                ttlInSeconds * 1000,
                dumpResult.getOrThrow(),
                RestoreParams().replace()
            )
            println(status)

            println("GET ${testRestoreStringKey1}")
            var getResult = client.get(testRestoreStringKey1)
            println(getResult)
            @Assert(getResult, testRestoreStringValue1)

            println("ttl ${testRestoreStringKey1}")
            var ttl = client.ttl(testRestoreStringKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= ttlInSeconds)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRestoreStringKey1)
        }
    }

    @TestCase
    public func testRestoreWithAbsttl(): Unit {
        let client = redisClient.getOrThrow()

        let testRestoreStringKey1 = "testDumpStringKey1"
        let testRestoreStringValue1 = "testRestoreStringValue1"
        let ttlInSeconds = 300
        try {
            println("SET ${testRestoreStringKey1}  ${testRestoreStringValue1} ")
            var status = client.set(testRestoreStringKey1, testRestoreStringValue1)
            println(status)

            println("DUMP ${testRestoreStringKey1}")
            var dumpResult = client.dump(testRestoreStringKey1)
            println(dumpResult)

            let exAtTime = DateTime.now().toUnixTimeStamp().toMilliseconds() + ttlInSeconds * 1000
            println("RESTORE ${testRestoreStringKey1} ${exAtTime} ${dumpResult.getOrThrow()} REPLACE ABSTTL")
            status = client.restore(
                testRestoreStringKey1,
                exAtTime,
                dumpResult.getOrThrow(),
                RestoreParams().absTtl().replace()
            )
            println(status)

            println("GET ${testRestoreStringKey1}")
            var getResult = client.get(testRestoreStringKey1)
            println(getResult)
            @Assert(getResult, testRestoreStringValue1)

            println("ttl ${testRestoreStringKey1}")
            var ttl = client.ttl(testRestoreStringKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(ttlInSeconds))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRestoreStringKey1)
        }
    }

    @TestCase
    public func testRestoreWithIdletime(): Unit {
        let client = redisClient.getOrThrow()

        let testRestoreStringKey1 = "testRestoreStringKey1"
        let testRestoreStringValue1 = "testRestoreStringValue1"
        let idleTime = 300
        try {
            println("SET ${testRestoreStringKey1}  ${testRestoreStringValue1} ")
            var status = client.set(testRestoreStringKey1, testRestoreStringValue1)
            println(status)

            println("DUMP ${testRestoreStringKey1}")
            var dumpResult = client.dump(testRestoreStringKey1)
            println(dumpResult)

            println("RESTORE ${testRestoreStringKey1} 0 ${dumpResult.getOrThrow()} REPLACE IDLETIME ${idleTime}")
            status = client.restore(
                testRestoreStringKey1,
                0,
                dumpResult.getOrThrow(),
                RestoreParams().replace().idleTime(idleTime)
            )
            println(status)

            println("GET ${testRestoreStringKey1}")
            var getResult = client.get(testRestoreStringKey1)
            println(getResult)
            @Assert(getResult, testRestoreStringValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRestoreStringKey1)
        }
    }

    @TestCase
    public func testRestoreWithFreq(): Unit {
        let client = redisClient.getOrThrow()

        let testRestoreStringKey1 = "testRestoreStringKey1"
        let testRestoreStringValue1 = "testRestoreStringValue1"
        let freq = 128
        try {
            println("SET ${testRestoreStringKey1}  ${testRestoreStringValue1} ")
            var status = client.set(testRestoreStringKey1, testRestoreStringValue1)
            println(status)

            println("DUMP ${testRestoreStringKey1}")
            var dumpResult = client.dump(testRestoreStringKey1)
            println(dumpResult)

            println("RESTORE ${testRestoreStringKey1} 0 ${dumpResult.getOrThrow()} REPLACE FREQ ${freq}")
            status = client.restore(
                testRestoreStringKey1,
                0,
                dumpResult.getOrThrow(),
                RestoreParams().replace().frequency(freq)
            )
            println(status)

            println("GET ${testRestoreStringKey1}")
            var getResult = client.get(testRestoreStringKey1)
            println(getResult)
            @Assert(getResult, testRestoreStringValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRestoreStringKey1)
        }
    }

    @TestCase
    public func testExpire(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireKey1 = "testExpireKey1"
        let testExpireValue1 = "testExpireValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireKey1}  ${testExpireValue1} ")
            var status = client.set(testExpireKey1, testExpireValue1)
            println(status)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} ")
            var expireResult = client.expire(testExpireKey1, expireSeconds)
            println(expireResult)

            println("ttl ${testExpireKey1}")
            var ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireKey1)
        }
    }

    @TestCase
    public func testExpireNX(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireKey1 = "testExpireKey1"
        let testExpireValue1 = "testExpireValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireKey1}  ${testExpireValue1} ")
            var status = client.set(testExpireKey1, testExpireValue1)
            println(status)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} NX")
            var expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            var ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} NX")
            expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireKey1)
        }
    }

    @TestCase
    public func testExpireXX(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireKey1 = "testExpireKey1"
        let testExpireValue1 = "testExpireValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireKey1}  ${testExpireValue1} ")
            var status = client.set(testExpireKey1, testExpireValue1)
            println(status)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} XX")
            var expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 0)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds}")
            expireResult = client.expire(testExpireKey1, expireSeconds)
            println(expireResult)
            @Assert(expireResult, 1)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} XX")
            expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            var ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds * 2} XX GT")
            expireResult = client.expire(testExpireKey1, expireSeconds * 2, ExpiryOption().xx().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds * 2)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds} XX LT")
            expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().xx().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireKey1)
        }
    }

    @TestCase
    public func testExpireGTAndLT(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireKey1 = "testExpireKey1"
        let testExpireValue1 = "testExpireValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireKey1}  ${testExpireValue1} ")
            var status = client.set(testExpireKey1, testExpireValue1)
            println(status)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds}")
            var expireResult = client.expire(testExpireKey1, expireSeconds)
            println(expireResult)
            @Assert(expireResult, 1)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds * 2} GT")
            expireResult = client.expire(testExpireKey1, expireSeconds * 2, ExpiryOption().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            var ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds * 2)

            println("EXPIRE ${testExpireKey1}  ${expireSeconds}  LT")
            expireResult = client.expire(testExpireKey1, expireSeconds, ExpiryOption().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireKey1}")
            ttl = client.ttl(testExpireKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= expireSeconds)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireKey1)
        }
    }

    @TestCase
    public func testPexpire(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireKey1 = "testPexpireKey1"
        let testPexpireValue1 = "testPexpireValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireKey1}  ${testPexpireValue1} ")
            var status = client.set(testPexpireKey1, testPexpireValue1)
            println(status)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} ")
            var expireResult = client.pexpire(testPexpireKey1, expireMills)
            println(expireResult)

            println("pttl ${testPexpireKey1}")
            var pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireKey1)
        }
    }

    @TestCase
    public func testPexpireNX(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireKey1 = "testPexpireKey1"
        let testPexpireValue1 = "testPexpireValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireKey1}  ${testPexpireValue1} ")
            var status = client.set(testPexpireKey1, testPexpireValue1)
            println(status)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} NX")
            var expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            var pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} NX")
            expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireKey1)
        }
    }

    @TestCase
    public func testPexpireXX(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireKey1 = "testPexpireKey1"
        let testPexpireValue1 = "testPexpireValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireKey1}  ${testPexpireValue1} ")
            var status = client.set(testPexpireKey1, testPexpireValue1)
            println(status)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} XX")
            var expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 0)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills}")
            expireResult = client.pexpire(testPexpireKey1, expireMills)
            println(expireResult)
            @Assert(expireResult, 1)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} XX")
            expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            var pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills * 2} XX GT")
            expireResult = client.pexpire(testPexpireKey1, expireMills * 2, ExpiryOption().xx().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills * 2)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills} XX LT")
            expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().xx().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireKey1)
        }
    }

    @TestCase
    public func testPexpireGTAndLT(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireKey1 = "testPexpireKey1"
        let testPexpireValue1 = "testPexpireValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireKey1}  ${testPexpireValue1} ")
            var status = client.set(testPexpireKey1, testPexpireValue1)
            println(status)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills}")
            var expireResult = client.pexpire(testPexpireKey1, expireMills)
            println(expireResult)
            @Assert(expireResult, 1)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills * 2} GT")
            expireResult = client.pexpire(testPexpireKey1, expireMills * 2, ExpiryOption().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            var pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills * 2)

            println("PEXPIRE ${testPexpireKey1}  ${expireMills}  LT")
            expireResult = client.pexpire(testPexpireKey1, expireMills, ExpiryOption().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireKey1}")
            pttl = client.pttl(testPexpireKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= expireMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireKey1)
        }
    }

    @TestCase
    public func testExpireAtAndExpireTime(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireAtKey1 = "testExpireAtKey1"
        let testExpireAtValue1 = "testExpireAtValue1"
        try {
            println("SET ${testExpireAtKey1}  ${testExpireAtValue1} ")
            var status = client.set(testExpireAtKey1, testExpireAtValue1)
            println(status)

            let expireTimeAt = DateTime.now().toUnixTimeStamp().toSeconds() + 300
            println("EXPIREAT ${testExpireAtKey1}  ${expireTimeAt}")
            var expireResult = client.expireAt(testExpireAtKey1, expireTimeAt)
            println(expireResult)
            @Assert(expireResult, 1)

            println("EXPIRETIME ${testExpireAtKey1}")
            var expireTime = client.expireTime(testExpireAtKey1)
            println(expireTime)
            @Assert(expireTime, expireTimeAt)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireAtKey1)
        }
    }

    @TestCase
    public func testExpireAtNX(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireAtKey1 = "testExpireAtKey1"
        let testExpireAtValue1 = "testExpireAtValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireAtKey1}  ${testExpireAtValue1} ")
            var status = client.set(testExpireAtKey1, testExpireAtValue1)
            println(status)

            let nowTimeSeconds = DateTime.now().toUnixTimeStamp().toSeconds()
            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds} NX")
            var expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            var ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds))

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds} NX")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireAtKey1)
        }
    }

    @TestCase
    public func testExpireAtXX(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireAtKey1 = "testExpireAtKey1"
        let testExpireAtValue1 = "testExpireAtValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireAtKey1}  ${testExpireAtValue1} ")
            var status = client.set(testExpireAtKey1, testExpireAtValue1)
            println(status)

            let nowTimeSeconds = DateTime.now().toUnixTimeStamp().toSeconds()
            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds} XX")
            var expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 0)

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds}")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds)
            println(expireResult)
            @Assert(expireResult, 1)

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds} XX")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            var ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds))

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds * 2} XX GT")
            expireResult = client.expireAt(
                testExpireAtKey1,
                nowTimeSeconds + expireSeconds * 2,
                ExpiryOption().xx().gt()
            )
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds * 2))

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds} XX LT")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().xx().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireAtKey1)
        }
    }

    @TestCase
    public func testExpireAtGTAndLT(): Unit {
        let client = redisClient.getOrThrow()

        let testExpireAtKey1 = "testExpireAtKey1"
        let testExpireAtValue1 = "testExpireAtValue1"
        let expireSeconds = 100
        try {
            println("SET ${testExpireAtKey1}  ${testExpireAtValue1} ")
            var status = client.set(testExpireAtKey1, testExpireAtValue1)
            println(status)

            println("EXPIRE ${testExpireAtKey1}  ${expireSeconds}")
            var expireResult = client.expire(testExpireAtKey1, expireSeconds)
            println(expireResult)
            @Assert(expireResult, 1)

            let nowTimeSeconds = DateTime.now().toUnixTimeStamp().toSeconds()
            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds * 2} GT")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds * 2, ExpiryOption().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            var ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds * 2))

            println("EXPIREAT ${testExpireAtKey1}  ${nowTimeSeconds + expireSeconds}  LT")
            expireResult = client.expireAt(testExpireAtKey1, nowTimeSeconds + expireSeconds, ExpiryOption().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("ttl ${testExpireAtKey1}")
            ttl = client.ttl(testExpireAtKey1)
            println(ttl)
            @Assert(ttl > 0 && ttl <= TestUtils.deviationTime(expireSeconds))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testExpireAtKey1)
        }
    }

    @TestCase
    public func testPexpireAtAndPxpireTime(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireAtKey1 = "testPexpireAtKey1"
        let testPexpireAtValue1 = "testPexpireAtValue1"
        try {
            println("SET ${testPexpireAtKey1}  ${testPexpireAtValue1} ")
            var status = client.set(testPexpireAtKey1, testPexpireAtValue1)
            println(status)

            let pexpireTimeAt = DateTime.now().toUnixTimeStamp().toMilliseconds() + 300 * 1000
            println("PEXPIREAT ${testPexpireAtKey1}  ${pexpireTimeAt}")
            var expireResult = client.pexpireAt(testPexpireAtKey1, pexpireTimeAt)
            println(expireResult)
            @Assert(expireResult, 1)

            println("EXPIRETIME ${testPexpireAtKey1}")
            var pexpireTime = client.pexpireTime(testPexpireAtKey1)
            println(pexpireTime)
            @Assert(pexpireTime, pexpireTimeAt)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireAtKey1)
        }
    }

    @TestCase
    public func testPexpireAtNX(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireAtKey1 = "testPexpireAtKey1"
        let testPexpireAtValue1 = "testPexpireAtValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireAtKey1}  ${testPexpireAtValue1} ")
            var status = client.set(testPexpireAtKey1, testPexpireAtValue1)
            println(status)

            let nowTimeMills = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills} NX")
            var expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            var pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills))

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills} NX")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().nx())
            println(expireResult)
            @Assert(expireResult, 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireAtKey1)
        }
    }

    @TestCase
    public func testPexpireAtXX(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireAtKey1 = "testPexpireAtKey1"
        let testPexpireAtValue1 = "testPexpireAtValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireAtKey1}  ${testPexpireAtValue1} ")
            var status = client.set(testPexpireAtKey1, testPexpireAtValue1)
            println(status)

            let nowTimeMills = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills} XX")
            var expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 0)

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills}")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills)
            println(expireResult)
            @Assert(expireResult, 1)

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills} XX")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().xx())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            var pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills))

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills * 2} XX GT")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills * 2, ExpiryOption().xx().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills * 2))

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills + expireMills} XX LT")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().xx().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireAtKey1)
        }
    }

    @TestCase
    public func testPexpireAtGTAndLT(): Unit {
        let client = redisClient.getOrThrow()

        let testPexpireAtKey1 = "testPexpireAtKey1"
        let testPexpireAtValue1 = "testPexpireAtValue1"
        let expireMills = 100 * 1000
        try {
            println("SET ${testPexpireAtKey1}  ${testPexpireAtValue1} ")
            var status = client.set(testPexpireAtKey1, testPexpireAtValue1)
            println(status)

            let nowTimeMills = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills+ expireMills}")
            var expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills)
            println(expireResult)
            @Assert(expireResult, 1)

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills+ expireMills * 2} GT")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills * 2, ExpiryOption().gt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            var pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills * 2))

            println("PEXPIREAT ${testPexpireAtKey1}  ${nowTimeMills+ expireMills}  LT")
            expireResult = client.pexpireAt(testPexpireAtKey1, nowTimeMills + expireMills, ExpiryOption().lt())
            println(expireResult)
            @Assert(expireResult, 1)

            println("pttl ${testPexpireAtKey1}")
            pttl = client.pttl(testPexpireAtKey1)
            println(pttl)
            @Assert(pttl > 0 && pttl <= TestUtils.deviationTime(expireMills))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testPexpireAtKey1)
        }
    }

    @TestCase
    public func testTouch(): Unit {
        let client = redisClient.getOrThrow()

        let testTouchKey1 = "{testTouch}Key1"
        let testTouchValue1 = "testTouchValue1"
        let testTouchKey2 = "{testTouch}Key2"
        let testTouchValue2 = "testTouchValue2"
        let testTouchNotExistKey = "{testTouch}NotExistKey"
        let sleepTimeSeconds = 3
        try {
            TestUtils.deleteKey(client, testTouchNotExistKey)

            println("TOUCH ${testTouchNotExistKey}")
            var touchCount = client.touch(testTouchNotExistKey)
            println(touchCount)
            @Assert(touchCount, 0)

            println("SET ${testTouchKey1}  ${testTouchValue1} ")
            var status = client.set(testTouchKey1, testTouchValue1)
            println(status)

            println("SET ${testTouchKey2}  ${testTouchValue2} ")
            status = client.set(testTouchKey2, testTouchValue2)
            println(status)

            println("sleep ${sleepTimeSeconds} seconds")
            sleep(Duration.second * sleepTimeSeconds)

            println("OBJECT IDLETIME ${testTouchKey1}")
            var idleTime = client.objectIdletime(testTouchKey1)
            println(idleTime)
            @Assert(idleTime.getOrThrow() >= sleepTimeSeconds)

            println("TOUCH ${testTouchKey1}")
            touchCount = client.touch(testTouchKey1)
            println(touchCount)
            @Assert(touchCount, 1)

            println("TOUCH ${testTouchKey1} ${testTouchKey2}")
            touchCount = client.touch(testTouchKey1, testTouchKey2)
            println(touchCount)
            @Assert(touchCount, 2)

            println("OBJECT IDLETIME ${testTouchKey2}")
            idleTime = client.objectIdletime(testTouchKey2)
            println(idleTime)
            @Assert(idleTime.getOrThrow() <= sleepTimeSeconds)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testTouchKey1)
            TestUtils.deleteKey(client, testTouchKey2)
        }
    }

    @TestCase
    public func testSort(): Unit {
        let client = redisClient.getOrThrow()

        let testSortNumberListKey1 = "testSortNumberListKey1"
        let testSortNumberListValue1: Array<String> = ["2", "1.1", "5", "3.2"]
        try {
            println("LPUSH ${testSortNumberListValue1}")
            let count = client.lpush(testSortNumberListKey1, testSortNumberListValue1)
            println(count)

            println("SORT ${testSortNumberListKey1}")
            let sortValues = client.sort(testSortNumberListKey1)
            println(sortValues)
            let expected = testSortNumberListValue1.clone()
            expected.sort()
            @Assert(sortValues.toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortNumberListKey1)
        }
    }

    @TestCase
    public func testSortToDest(): Unit {
        let client = redisClient.getOrThrow()

        let testSortNumberListKey1 = "{testSortToDest}NumberListKey1"
        let testSortNumberListValue1: Array<String> = ["2", "1.1", "5", "3.2"]

        let testSortNumberDestKey1 = "{testSortToDest}NumberDestKey1"
        try {
            println("LPUSH ${testSortNumberListValue1}")
            let count = client.lpush(testSortNumberListKey1, testSortNumberListValue1)
            println(count)

            println("SORT ${testSortNumberListKey1} STORE ${testSortNumberDestKey1}")
            let sortNumbers = client.sort(testSortNumberListKey1, testSortNumberDestKey1)
            println(sortNumbers)

            println("LRANGE ${testSortNumberDestKey1} 0 3")
            let sortValues = client.lrange(testSortNumberDestKey1, 0, client.llen(testSortNumberDestKey1) - 1)
            println(sortValues)
            let expected = testSortNumberListValue1.clone()
            expected.sort()
            @Assert(sortValues.toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortNumberListKey1)
            TestUtils.deleteKey(client, testSortNumberDestKey1)
        }
    }

    @TestCase
    public func testSortByAlpha(): Unit {
        let client = redisClient.getOrThrow()

        let testSortAplphaListKey1 = "testSortAplphaListKey1"
        let testSortAplphaListValue1: Array<String> = ["c", "a", "b", "d", "e", "f"]
        try {
            println("LPUSH ${testSortAplphaListKey1}")
            let count = client.lpush(testSortAplphaListKey1, testSortAplphaListValue1)
            println(count)

            println("SORT ${testSortAplphaListKey1} ALPHA")
            var sortValues = client.sort(testSortAplphaListKey1, SortingParams().alpha())
            println(sortValues)
            var expected = testSortAplphaListValue1.clone()
            expected.sort()
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} ASC")
            sortValues = client.sort(testSortAplphaListKey1, SortingParams().alpha().asc())
            println(sortValues)
            expected = testSortAplphaListValue1.clone()
            expected.sort()
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} DESC")
            sortValues = client.sort(testSortAplphaListKey1, SortingParams().alpha().desc())
            expected = ["f", "e", "d", "c", "b", "a"]
            println(sortValues)
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} ALPHA DESC LIMIT 0 3")
            sortValues = client.sort(testSortAplphaListKey1, SortingParams().alpha().desc().limit(0, 3))
            expected = ["f", "e", "d"]
            println(sortValues)
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortAplphaListKey1)
        }
    }

    @TestCase
    public func testSortByPatternAndStore(): Unit {
        let client = redisClient.getOrThrow()
        if (let Some(config) <- (client.getClientConfig() as ClusterRedisClientConfig)) {
            @Assert(true)
            return
        }
        let testSortByPatternListKey1 = "testSortByPatternListKey1"
        let testSortByPatternListValue1: Array<String> = ["3", "2", "1"]
        let objectKey1 = "object_1"
        let objectValue1 = "4"
        let objectKey2 = "object_2"
        let objectValue2 = "3"
        let objectKey3 = "object_3"
        let objectValue3 = "5"
        let testSortByPatternDestListKey1 = "testSortByPatternListKey1"
        try {
            println("LPUSH ${testSortByPatternListKey1} ${testSortByPatternListValue1}")
            let count = client.lpush(testSortByPatternListKey1, testSortByPatternListValue1)
            println(count)

            println("SET ${objectKey1} ${objectValue1}")
            var status = client.set(objectKey1, objectValue1)
            println(status)

            println("SET ${objectKey2} ${objectValue2}")
            status = client.set(objectKey2, objectValue2)
            println(status)

            println("SET ${objectKey3} ${objectValue3}")
            status = client.set(objectKey3, objectValue3)
            println(status)

            println("SORT ${testSortByPatternListKey1} BY object_*")
            var sortValues = client.sort(testSortByPatternListKey1, SortingParams().by("object_*"))
            println(sortValues)
            var expected = ["2", "1", "3"]
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortByPatternListKey1} BY object_* STORE ${testSortByPatternDestListKey1}")
            var storeCount = client.sort(
                testSortByPatternListKey1,
                SortingParams().by("object_*"),
                testSortByPatternDestListKey1
            )
            println(storeCount)

            println("LRANGE ${testSortByPatternDestListKey1} 0 ${testSortByPatternListValue1.size -1}")
            let storeSortValues = client.lrange(
                testSortByPatternDestListKey1,
                0,
                client.llen(testSortByPatternDestListKey1) - 1
            )
            println(storeSortValues)
            @Assert(storeSortValues.toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortByPatternListKey1)
            TestUtils.deleteKey(client, objectKey1)
            TestUtils.deleteKey(client, objectKey2)
            TestUtils.deleteKey(client, objectKey3)
            TestUtils.deleteKey(client, testSortByPatternDestListKey1)
        }
    }

    @TestCase
    public func testSortByGETAndStore(): Unit {
        let client = redisClient.getOrThrow()
        if (let Some(config) <- (client.getClientConfig() as ClusterRedisClientConfig)) {
            @Assert(true)
            return
        }
        let testSortGetPatternListKey1 = "testSortGetPatternListKey1"
        let testSortGetPatternListValue1: Array<String> = ["3", "2", "1"]
        let objectKey1 = "object_1"
        let objectValue1 = "4"
        let objectKey2 = "object_2"
        let objectValue2 = "3"
        let objectKey3 = "object_3"
        let objectValue3 = "5"
        let testSortGetPatternDestListKey1 = "testSortGetPatternDestListKey1"
        try {
            println("LPUSH ${testSortGetPatternListKey1} ${testSortGetPatternListValue1}")
            let count = client.lpush(testSortGetPatternListKey1, testSortGetPatternListValue1)
            println(count)

            println("SET ${objectKey1} ${objectValue1}")
            var status = client.set(objectKey1, objectValue1)
            println(status)

            println("SET ${objectKey2} ${objectValue2}")
            status = client.set(objectKey2, objectValue2)
            println(status)

            println("SET ${objectKey3} ${objectValue3}")
            status = client.set(objectKey3, objectValue3)
            println(status)

            println("SORT ${testSortGetPatternListKey1} GET object_*")
            var sortValues = client.sort(testSortGetPatternListKey1, SortingParams().get("object_*"))
            println(sortValues)
            var expected = ["4", "3", "5"]
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortGetPatternListKey1} GET object_* STORE ${testSortGetPatternDestListKey1}")
            var storeCount = client.sort(
                testSortGetPatternListKey1,
                SortingParams().get("object_*"),
                testSortGetPatternDestListKey1
            )
            println(storeCount)

            println("LRANGE ${testSortGetPatternDestListKey1} 0 ${testSortGetPatternListValue1.size -1}")
            let storeSortValues = client.lrange(
                testSortGetPatternDestListKey1,
                0,
                client.llen(testSortGetPatternDestListKey1) - 1
            )
            println(storeSortValues)
            @Assert(storeSortValues.toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortGetPatternListKey1)
            TestUtils.deleteKey(client, objectKey1)
            TestUtils.deleteKey(client, objectKey2)
            TestUtils.deleteKey(client, objectKey3)
            TestUtils.deleteKey(client, testSortGetPatternDestListKey1)
        }
    }

    @TestCase
    public func testSortReadOnlyByAlpha(): Unit {
        let client = redisClient.getOrThrow()

        let testSortAplphaListKey1 = "{testSortReadOnlyByAlpha}ListKey1"
        let testSortAplphaListValue1: Array<String> = ["c", "a", "b", "d", "e", "f"]
        try {
            println("LPUSH ${testSortAplphaListKey1}")
            let count = client.lpush(testSortAplphaListKey1, testSortAplphaListValue1)
            println(count)

            println("SORT ${testSortAplphaListKey1} ALPHA")
            var sortValues = client.sortReadonly(testSortAplphaListKey1, SortingParams().alpha())
            println(sortValues)
            var expected = testSortAplphaListValue1.clone()
            expected.sort()
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} ASC")
            sortValues = client.sortReadonly(testSortAplphaListKey1, SortingParams().alpha().asc())
            println(sortValues)
            expected = testSortAplphaListValue1.clone()
            expected.sort()
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} DESC")
            sortValues = client.sort(testSortAplphaListKey1, SortingParams().alpha().desc())
            expected = ["f", "e", "d", "c", "b", "a"]
            println(sortValues)
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)

            println("SORT ${testSortAplphaListKey1} ALPHA DESC LIMIT 0 3")
            sortValues = client.sortReadonly(testSortAplphaListKey1, SortingParams().alpha().desc().limit(0, 3))
            expected = ["f", "e", "d"]
            println(sortValues)
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortAplphaListKey1)
        }
    }

    @TestCase
    public func testSortReadOnlyByPattern(): Unit {
        let client = redisClient.getOrThrow()
        if (let Some(config) <- (client.getClientConfig() as ClusterRedisClientConfig)) {
            @Assert(true)
            return
        }
        let testSortByPatternListKey1 = "testSortByPatternListKey1"
        let testSortByPatternListValue1: Array<String> = ["3", "2", "1"]
        let objectKey1 = "object_1"
        let objectValue1 = "4"
        let objectKey2 = "object_2"
        let objectValue2 = "3"
        let objectKey3 = "object_3"
        let objectValue3 = "5"
        let testSortByPatternDestListKey1 = "testSortByPatternListKey1"
        try {
            println("LPUSH ${testSortByPatternListKey1} ${testSortByPatternListValue1}")
            let count = client.lpush(testSortByPatternListKey1, testSortByPatternListValue1)
            println(count)

            println("SET ${objectKey1} ${objectValue1}")
            var status = client.set(objectKey1, objectValue1)
            println(status)

            println("SET ${objectKey2} ${objectValue2}")
            status = client.set(objectKey2, objectValue2)
            println(status)

            println("SET ${objectKey3} ${objectValue3}")
            status = client.set(objectKey3, objectValue3)
            println(status)

            println("SORT ${testSortByPatternListKey1} BY object_*")
            var sortValues = client.sortReadonly(testSortByPatternListKey1, SortingParams().by("object_*"))
            println(sortValues)
            var expected = ["2", "1", "3"]
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortByPatternListKey1)
            TestUtils.deleteKey(client, objectKey1)
            TestUtils.deleteKey(client, objectKey2)
            TestUtils.deleteKey(client, objectKey3)
            TestUtils.deleteKey(client, testSortByPatternDestListKey1)
        }
    }

    @TestCase
    public func testSortReadOnlyByGET(): Unit {
        let client = redisClient.getOrThrow()
        if (let Some(config) <- (client.getClientConfig() as ClusterRedisClientConfig)) {
            @Assert(true)
            return
        }
        let testSortGetPatternListKey1 = "testSortGetPatternListKey1"
        let testSortGetPatternListValue1: Array<String> = ["3", "2", "1"]
        let objectKey1 = "object_1"
        let objectValue1 = "4"
        let objectKey2 = "object_2"
        let objectValue2 = "3"
        let objectKey3 = "object_3"
        let objectValue3 = "5"
        let testSortGetPatternDestListKey1 = "testSortGetPatternDestListKey1"
        try {
            println("LPUSH ${testSortGetPatternListKey1} ${testSortGetPatternListValue1}")
            let count = client.lpush(testSortGetPatternListKey1, testSortGetPatternListValue1)
            println(count)

            println("SET ${objectKey1} ${objectValue1}")
            var status = client.set(objectKey1, objectValue1)
            println(status)

            println("SET ${objectKey2} ${objectValue2}")
            status = client.set(objectKey2, objectValue2)
            println(status)

            println("SET ${objectKey3} ${objectValue3}")
            status = client.set(objectKey3, objectValue3)
            println(status)

            println("SORT ${testSortGetPatternListKey1} GET object_*")
            var sortValues = client.sortReadonly(testSortGetPatternListKey1, SortingParams().get("object_*"))
            println(sortValues)
            var expected = ["4", "3", "5"]
            @Assert(TestUtils.extractToNoneOptionList(sortValues).toArray(), expected)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testSortGetPatternListKey1)
            TestUtils.deleteKey(client, objectKey1)
            TestUtils.deleteKey(client, objectKey2)
            TestUtils.deleteKey(client, objectKey3)
            TestUtils.deleteKey(client, testSortGetPatternDestListKey1)
        }
    }

    @TestCase
    public func testDel(): Unit {
        let client = redisClient.getOrThrow()

        let testDelStringKey1 = "{testDel}StringKey1"
        let testDelStringValue1 = "testDelStringValue1"
        let testDelStringKey2 = "{testDel}StringKey2"
        let testDelStringValue2 = "testDelStringValue2"
        let testDelListKey3 = "{testDel}ListKey3"
        let testDelListValue3 = ["a", "b", "c", "d"]
        let testDelHashKey4 = "{testDel}HashKey4"
        let testDelHashFiled1 = "testDelHashFiled1"
        let testDelHashFiledValue1 = "testDelHashFiledValue1"
        let testDelHashFiled2 = "testDelHashFiled2"
        let testDelHashFiledValue2 = "testDelHashFiledValue2"
        let hash = HashMap<String, String>()
        hash.add(testDelHashFiled1, testDelHashFiledValue1)
        hash.add(testDelHashFiled2, testDelHashFiledValue2)
        let testDelNotExistKey = "{testDel}NotExistKey"
        try {
            println("SET ${testDelStringKey1} ${testDelStringValue1}")
            var status = client.set(testDelStringKey1, testDelStringValue1)
            println(status)

            println("SET ${testDelStringKey2} ${testDelStringValue2}")
            status = client.set(testDelStringKey2, testDelStringValue2)
            println(status)

            println("LPUSH ${testDelListKey3} ${testDelListValue3}")
            let count = client.lpush(testDelListKey3, testDelListValue3)
            println(count)

            println(
                "HMSET ${testDelHashKey4}  MAP{${testDelHashFiled1}=${testDelHashFiledValue1}, ${testDelHashFiled2}=${testDelHashFiledValue2}}"
            )
            var hmsetResult = client.hmset(testDelHashKey4, hash)
            println(hmsetResult)

            println("GET ${testDelStringKey1}")
            var getResult = client.get(testDelStringKey1)
            println(getResult)
            @Assert(getResult, testDelStringValue1)

            println("GET ${testDelStringKey2}")
            getResult = client.get(testDelStringKey2)
            println(getResult)
            @Assert(getResult, testDelStringValue2)

            println("LPOP ${testDelListKey3}")
            var popResult = client.lpop(testDelListKey3)
            println(popResult)
            @Assert(popResult, "d")

            println("HGET ${testDelHashKey4}, ${testDelHashFiled1}")
            var hgetResult = client.hget(testDelHashKey4, testDelHashFiled1)
            println(hgetResult)
            @Assert(hgetResult, testDelHashFiledValue1)

            println("DEL ${testDelStringKey1}")
            var delCount = client.del(testDelStringKey1)
            println(delCount)
            @Assert(delCount, 1)

            println("GET ${testDelStringKey1}")
            getResult = client.get(testDelStringKey1)
            println(getResult)
            @Assert(getResult, None)

            println("DEL ${testDelStringKey2} ${testDelListKey3} ${testDelHashKey4} ${testDelNotExistKey}")
            delCount = client.del(testDelStringKey2, testDelListKey3, testDelHashKey4, testDelNotExistKey)
            println(delCount)
            @Assert(delCount, 3)

            println("GET ${testDelStringKey1}")
            getResult = client.get(testDelStringKey2)
            println(getResult)
            @Assert(getResult, None)

            println("LPOP ${testDelListKey3}")
            popResult = client.lpop(testDelListKey3)
            println(popResult)
            @Assert(popResult, None)

            println("HGET ${testDelHashKey4}, ${testDelHashFiled1}")
            hgetResult = client.hget(testDelHashKey4, testDelHashFiled1)
            println(hgetResult)
            @Assert(hgetResult, None)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testDelStringKey1)
            TestUtils.deleteKey(client, testDelStringKey2)
            TestUtils.deleteKey(client, testDelListKey3)
            TestUtils.deleteKey(client, testDelHashKey4)
        }
    }

    @TestCase
    public func testUnlink(): Unit {
        let client = redisClient.getOrThrow()

        let testUnlinkStringKey1 = "{testUnlink}StringKey1"
        let testUnlinkStringValue1 = "testUnlinkStringValue1"
        let testUnlinkStringKey2 = "{testUnlink}StringKey2"
        let testUnlinkStringValue2 = "testUnlinkStringValue2"
        let testUnlinkListKey3 = "{testUnlink}ListKey3"
        let testUnlinkListValue3 = ["h", "i", "j", "k", "l", "m"]
        let testUnlinkHashKey4 = "{testUnlink}HashKey4"
        let testUnlinkHashFiled1 = "testUnlinkHashFiled1"
        let testUnlinkHashFiledValue1 = "testUnlinkHashFiledValue1"
        let testUnlinkHashFiled2 = "testUnlinkHashFiled2"
        let testUnlinkHashFiledValue2 = "testUnlinkHashFiledValue2"
        let hash = HashMap<String, String>()
        hash.add(testUnlinkHashFiled1, testUnlinkHashFiledValue1)
        hash.add(testUnlinkHashFiled2, testUnlinkHashFiledValue2)
        let testUnlinkNotExistKey = "{testUnlink}NotExistKey"
        try {
            TestUtils.deleteKey(client, testUnlinkNotExistKey)

            println("SET ${testUnlinkStringKey1} ${testUnlinkStringValue1}")
            var status = client.set(testUnlinkStringKey1, testUnlinkStringValue1)
            println(status)

            println("SET ${testUnlinkStringKey2} ${testUnlinkStringValue2}")
            status = client.set(testUnlinkStringKey2, testUnlinkStringValue2)
            println(status)

            println("LPUSH ${testUnlinkListKey3} ${testUnlinkListValue3}")
            let count = client.lpush(testUnlinkListKey3, testUnlinkListValue3)
            println(count)

            println(
                "HMSET ${testUnlinkHashKey4}  MAP{${testUnlinkHashFiled1}=${testUnlinkHashFiledValue1}, ${testUnlinkHashFiled2}=${testUnlinkHashFiledValue2}}"
            )
            var hmsetResult = client.hmset(testUnlinkHashKey4, hash)
            println(hmsetResult)

            println("GET ${testUnlinkStringKey1}")
            var getResult = client.get(testUnlinkStringKey1)
            println(getResult)
            @Assert(getResult, testUnlinkStringValue1)

            println("GET ${testUnlinkStringKey2}")
            getResult = client.get(testUnlinkStringKey2)
            println(getResult)
            @Assert(getResult, testUnlinkStringValue2)

            println("LPOP ${testUnlinkListKey3}")
            var popResult = client.lpop(testUnlinkListKey3)
            println(popResult)
            @Assert(popResult, "m")

            println("HGET ${testUnlinkHashKey4}, ${testUnlinkHashFiled1}")
            var hgetResult = client.hget(testUnlinkHashKey4, testUnlinkHashFiled1)
            println(hgetResult)
            @Assert(hgetResult, testUnlinkHashFiledValue1)

            println("UNLINK ${testUnlinkStringKey1}")
            var unlinkCount = client.unlink(testUnlinkStringKey1)
            println(unlinkCount)
            @Assert(unlinkCount, 1)

            println("GET ${testUnlinkStringKey1}")
            getResult = client.get(testUnlinkStringKey1)
            println(getResult)
            @Assert(getResult, None)

            println(
                "UNLINK ${testUnlinkStringKey2} ${testUnlinkListKey3} ${testUnlinkHashKey4} ${testUnlinkNotExistKey}")
            unlinkCount = client.unlink(
                testUnlinkStringKey2,
                testUnlinkListKey3,
                testUnlinkHashKey4,
                testUnlinkNotExistKey
            )
            println(unlinkCount)
            @Assert(unlinkCount, 3)

            println("GET ${testUnlinkStringKey1}")
            getResult = client.get(testUnlinkStringKey2)
            println(getResult)
            @Assert(getResult, None)

            println("LPOP ${testUnlinkListKey3}")
            popResult = client.lpop(testUnlinkListKey3)
            println(popResult)
            @Assert(popResult, None)

            println("HGET ${testUnlinkHashKey4}, ${testUnlinkHashFiled1}")
            hgetResult = client.hget(testUnlinkHashKey4, testUnlinkHashFiled1)
            println(hgetResult)
            @Assert(hgetResult, None)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testUnlinkStringKey1)
            TestUtils.deleteKey(client, testUnlinkStringKey2)
            TestUtils.deleteKey(client, testUnlinkListKey3)
            TestUtils.deleteKey(client, testUnlinkHashKey4)
        }
    }

    @TestCase
    public func testRename(): Unit {
        let client = redisClient.getOrThrow()

        let testRenameFromStringKey1 = "{testRename}FromStringKey1"
        let testRenameFromStringValue1 = "testRenameFromStringValue1"
        let testRenameToStringKey1 = "{testRename}ToStringKey1"
        let testRenameFromNotExistKey = "{testRename}FromNotExistKey"
        try {
            TestUtils.deleteKey(client, testRenameFromNotExistKey)

            try {
                println("REANME ${testRenameFromNotExistKey} ${testRenameToStringKey1}")
                var renameResult = client.rename(testRenameFromNotExistKey, testRenameToStringKey1)
                println(renameResult)
                @Assert(false)
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(true)
            }

            println("SET ${testRenameFromStringKey1} ${testRenameFromStringValue1}")
            var status = client.set(testRenameFromStringKey1, testRenameFromStringValue1)
            println(status)

            println("REANME ${testRenameFromStringKey1} ${testRenameToStringKey1}")
            var renameResult = client.rename(testRenameFromStringKey1, testRenameToStringKey1)
            println(renameResult)
            @Assert(renameResult, "OK")

            println("SET ${testRenameFromStringKey1} ${testRenameFromStringValue1}")
            status = client.set(testRenameFromStringKey1, testRenameFromStringValue1)
            println(status)

            println("REANME ${testRenameFromStringKey1} ${testRenameToStringKey1}")
            renameResult = client.rename(testRenameFromStringKey1, testRenameToStringKey1)
            println(renameResult)
            @Assert(renameResult, "OK")

            println("GET ${testRenameToStringKey1}")
            var getResult = client.get(testRenameToStringKey1)
            println(getResult)
            @Assert(getResult, testRenameFromStringValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRenameFromStringKey1)
            TestUtils.deleteKey(client, testRenameToStringKey1)
        }
    }

    @TestCase
    public func testRenameNx(): Unit {
        let client = redisClient.getOrThrow()

        let testRenameNxFromStringKey1 = "{testRenameNx}FromStringKey1"
        let testRenameNxFromStringValue1 = "testRenameNxFromStringValue1"
        let testRenameNxToStringKey1 = "{testRenameNx}ToStringKey1"
        let testRenameNxFromNotExistKey = "{testRenameNx}FromNotExistKey"
        try {
            TestUtils.deleteKey(client, testRenameNxFromNotExistKey)

            try {
                println("REANMENX ${testRenameNxFromNotExistKey} ${testRenameNxToStringKey1}")
                var renameResult = client.renamenx(testRenameNxFromNotExistKey, testRenameNxToStringKey1)
                println(renameResult)
                @Assert(false)
            } catch (ex: Exception) {
                @Assert(true)
            }

            println("SET ${testRenameNxFromStringKey1} ${testRenameNxFromStringValue1}")
            var status = client.set(testRenameNxFromStringKey1, testRenameNxFromStringValue1)
            println(status)

            println("REANME ${testRenameNxFromStringKey1} ${testRenameNxToStringKey1}")
            var renameResult = client.renamenx(testRenameNxFromStringKey1, testRenameNxToStringKey1)
            println(renameResult)
            @Assert(renameResult, 1)

            println("SET ${testRenameNxFromStringKey1} ${testRenameNxFromStringValue1}")
            status = client.set(testRenameNxFromStringKey1, testRenameNxFromStringValue1)
            println(status)

            println("REANME ${testRenameNxFromStringKey1} ${testRenameNxToStringKey1}")
            renameResult = client.renamenx(testRenameNxFromStringKey1, testRenameNxToStringKey1)
            println(renameResult)
            @Assert(renameResult, 0)

            println("GET ${testRenameNxToStringKey1}")
            var getResult = client.get(testRenameNxToStringKey1)
            println(getResult)
            @Assert(getResult, testRenameNxFromStringValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRenameNxFromStringKey1)
            TestUtils.deleteKey(client, testRenameNxToStringKey1)
        }
    }

    @TestCase
    public func testMemoryUsage(): Unit {
        let client = redisClient.getOrThrow()

        let testMemoryUsageStringKey1 = "testMemoryUsageKey1"
        let testMemoryUsageStringValue1 = "testMemoryUsageValue1"
        let testMemoryUsageListKey1 = "testMemoryUsageListKey1"
        let testMemoryUsageListValue1 = [
            "ASampleListValue1",
            "ASampleListValue2",
            "ASampleListValue3",
            "ASampleListValue4",
            "ASampleListValue5",
            "ASampleListValue6",
            "ASampleListValue7",
            "ASampleListValue8",
            "ASampleListValue9"
        ]
        let testMemoryUsageNotExistKey = "testMemoryUsageNotExistKey"
        try {
            TestUtils.deleteKey(client, testMemoryUsageNotExistKey)
            var memUsage = client.memoryUsage(testMemoryUsageNotExistKey)
            @Assert(memUsage, None)

            println("SET ${testMemoryUsageStringKey1} ${testMemoryUsageStringValue1}")
            var status = client.set(testMemoryUsageStringKey1, testMemoryUsageStringValue1)
            println(status)

            memUsage = client.memoryUsage(testMemoryUsageStringKey1)
            @Assert(memUsage.getOrThrow() > 0)

            println("LPUSH ${testMemoryUsageListKey1} ${testMemoryUsageListValue1}")
            var count = client.lpush(testMemoryUsageListKey1, testMemoryUsageListValue1)
            println(count)

            memUsage = client.memoryUsage(testMemoryUsageListKey1)
            @Assert(memUsage.getOrThrow() > 0)

            memUsage = client.memoryUsage(testMemoryUsageListKey1, 3)
            @Assert(memUsage.getOrThrow() > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testMemoryUsageStringKey1)
            TestUtils.deleteKey(client, testMemoryUsageListKey1)
        }
    }

    @TestCase
    public func testScan(): Unit {
        let client = redisClient.getOrThrow()

        let testScanStringKey1 = "{testScan}StringKey1"
        let testScanStringValue1 = "testScanStringValue1"
        let testScanStringKey2 = "{testScan}StringKey2"
        let testScanStringValue2 = "testScanStringValue2"
        let testScanStringKey3 = "{testScan}StringKey3"
        let testScanStringValue3 = "testScanStringValue3"
        let testScanStringKey4 = "{testScan}StringKey4"
        let testScanStringValue4 = "testScanStringValue4"
        let testScanListKey1 = "testScanListKey1"
        let testScanListValue1 = ["aa", "bb", "cc", "dd", "ee", "ff"]
        let testScanListKey2 = "testScanListKey2"
        let testScanListValue2 = ["hh", "ii", "jj", "kk", "ll", "mm"]
        let testScanHashKey1 = "testScanHashKey1"
        let testScanHashKeyFiled1 = "testScanHashKeyFiled1"
        let testScanHashKeyFiledValue1 = "testScanHashKeyFiledValue1"
        let testScanHashKeyFiled2 = "testScanHashKeyFiled2"
        let testScanHashKeyFiledValue2 = "testScanHashKeyFiledValue2"
        let hash = HashMap<String, String>()
        hash.add(testScanHashKeyFiled1, testScanHashKeyFiledValue1)
        hash.add(testScanHashKeyFiled2, testScanHashKeyFiledValue2)
        try {
            println(
                "MSET ${testScanStringKey1} ${testScanStringValue1} ${testScanStringKey2} ${testScanStringValue2} ${testScanStringKey3} ${testScanStringValue3} ${testScanStringKey4} ${testScanStringValue4}"
            )
            let msetResult = client.mset(
                testScanStringKey1,
                testScanStringValue1,
                testScanStringKey2,
                testScanStringValue2,
                testScanStringKey3,
                testScanStringValue3,
                testScanStringKey4,
                testScanStringValue4
            )
            println(msetResult)

            println("LPUSH ${testScanListKey1} ${testScanListValue1}")
            var lpushCount = client.lpush(testScanListKey1, testScanListValue1)
            println(lpushCount)

            println("LPUSH ${testScanListKey2} ${testScanListValue2}")
            lpushCount = client.lpush(testScanListKey2, testScanListValue2)
            println(lpushCount)

            println("HMSET ${testScanHashKey1} ${hash}")
            var hmsetResult = client.hmset(testScanHashKey1, hash)
            println(hmsetResult)

            println("SCAN 0")
            var (cursor, scanResults) = client.scan("0")
            println(cursor)
            println(scanResults)
            @Assert(scanResults.size >= 0)

            println("SCAN 0 match {testScan}String* count 3")
            (cursor, scanResults) = client.scan("0", ScanParams().Match("{testScan}String*").count(3))
            println(cursor)
            println(scanResults)

            println("SCAN 0 type hash")
            (cursor, scanResults) = client.scan("0", ScanParams().Type("hash"))
            println(cursor)
            println(scanResults)
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testScanStringKey1)
            TestUtils.deleteKey(client, testScanStringKey2)
            TestUtils.deleteKey(client, testScanStringKey3)
            TestUtils.deleteKey(client, testScanStringKey4)
            TestUtils.deleteKey(client, testScanListKey1)
            TestUtils.deleteKey(client, testScanListKey2)
            TestUtils.deleteKey(client, testScanHashKey1)
        }
    }

    @TestCase
    public func testRandomKey(): Unit {
        let client = redisClient.getOrThrow()

        let testRandomStringKey1 = "{testRandomKey}StringKey1"
        let testRandomStringValue1 = "testRandomStringValue1"
        let testRandomStringKey2 = "{testRandomKey}StringKey2"
        let testRandomStringValue2 = "testRandomStringValue2"
        let testRandomListKey1 = "testRandomListKey1"
        let testRandomListValue1 = ["aa", "bb", "cc", "dd", "ee", "ff"]
        let testRandomListKey2 = "testRandomListKey2"
        let testRandomListValue2 = ["hh", "ii", "jj", "kk", "ll", "mm"]
        let testRandomHashKey1 = "testRandomHashKey1"
        let testRandomHashKeyFiled1 = "testRandomHashKeyFiled1"
        let testRandomHashKeyFiledValue1 = "testRandomHashKeyFiledValue1"
        let testRandomHashKeyFiled2 = "testRandomHashKeyFiled2"
        let testRandomHashKeyFiledValue2 = "testRandomHashKeyFiledValue2"
        let hash = HashMap<String, String>()
        hash.add(testRandomHashKeyFiled1, testRandomHashKeyFiledValue1)
        hash.add(testRandomHashKeyFiled2, testRandomHashKeyFiledValue2)
        try {
            println("FLUSHDB")
            var status = client.flushDB()
            println(status)

            println("RANDOMEKEY")
            var result = client.randomKey()
            println(result)
            @Assert(result.isNone())

            println(
                "MSET ${testRandomStringKey1} ${testRandomStringValue1} ${testRandomStringKey2} ${testRandomStringValue2}"
            )
            let msetResult = client.mset(
                testRandomStringKey1,
                testRandomStringValue1,
                testRandomStringKey2,
                testRandomStringValue2
            )
            println(msetResult)

            println("LPUSH ${testRandomListKey1} ${testRandomListValue1}")
            var lpushCount = client.lpush(testRandomListKey1, testRandomListValue1)
            println(lpushCount)

            println("LPUSH ${testRandomListKey2} ${testRandomListValue2}")
            lpushCount = client.lpush(testRandomListKey2, testRandomListValue2)
            println(lpushCount)

            println("HMSET ${testRandomHashKey1} ${hash}")
            var hmsetResult = client.hmset(testRandomHashKey1, hash)
            println(hmsetResult)

            println("RANDOMEKEY")
            result = client.randomKey()
            println(result)
            @Assert(result.isSome())
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, testRandomStringKey1)
            TestUtils.deleteKey(client, testRandomStringKey2)
            TestUtils.deleteKey(client, testRandomListKey1)
            TestUtils.deleteKey(client, testRandomListKey2)
            TestUtils.deleteKey(client, testRandomHashKey1)
        }
    }

    @TestCase
    public func testObjectRefcount(): Unit {
        let client = redisClient.getOrThrow()
        let testObjectRefCountKey1 = "testObjectRefCountKey1"
        let testObjectRefCountValue1 = "testObjectRefCountValue1"
        let testObjectRefCountKey2 = "testObjectRefCountKey2"
        let testObjectRefCountValue2 = "100"
        try {
            println("SET ${testObjectRefCountKey1} ${testObjectRefCountValue1}")
            var result = client.set(testObjectRefCountKey1, testObjectRefCountValue1)
            println(result)

            println("OBJECT  REFCOUNT ${testObjectRefCountKey1}")
            var count = client.objectRefcount(testObjectRefCountKey1)
            println(count)
            @Assert(count, 1)

            println("SET ${testObjectRefCountKey2} ${testObjectRefCountValue2}")
            result = client.set(testObjectRefCountKey2, testObjectRefCountValue2)
            println(result)

            println("OBJECT  REFCOUNT ${testObjectRefCountKey2}")
            count = client.objectRefcount(testObjectRefCountKey2)
            println(count)
            @Assert(count, Int64(Int32.Max))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testObjectRefCountKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testObjectRefCountKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testObjectEncoding(): Unit {
        let client = redisClient.getOrThrow()
        let testObjectEncodingKey1 = "testObjectEncodingKey1"
        let testObjectEncodingValue1 = "testObjectEncodingValue1"
        let testObjectEncodingKey2 = "testObjectEncodingKey2"
        let testObjectEncodingValue2 = "100"
        try {
            println("SET ${testObjectEncodingKey1} ${testObjectEncodingValue1}")
            var result = client.set(testObjectEncodingKey1, testObjectEncodingValue1)
            println(result)

            println("OBJECT ENCODING ${testObjectEncodingKey1}")
            var encoding = client.objectEncoding(testObjectEncodingKey1)
            println(encoding)
            @Assert(encoding, "embstr")

            println("SET ${testObjectEncodingKey2} ${testObjectEncodingValue2}")
            result = client.set(testObjectEncodingKey2, testObjectEncodingValue2)
            println(result)

            println("OBJECT ENCODING ${testObjectEncodingKey2}")
            encoding = client.objectEncoding(testObjectEncodingKey2)
            println(encoding)
            @Assert(encoding, "int")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testObjectEncodingKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testObjectEncodingKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testObjectIdleTime(): Unit {
        let client = redisClient.getOrThrow()
        let testObjectIdleTimeKey1 = "testObjectIdleTimeKey1"
        let testObjectIdleTimeValue1 = "testObjectdleTimeValue1"
        try {
            println("SET ${testObjectIdleTimeKey1} ${testObjectIdleTimeValue1}")
            var result = client.set(testObjectIdleTimeKey1, testObjectIdleTimeValue1)
            println(result)

            sleep(Duration.second * 2)

            println("OBJECT IDLETIME ${testObjectIdleTimeKey1}")
            var idletime = client.objectIdletime(testObjectIdleTimeKey1)
            println(idletime.getOrThrow())
            @Assert(idletime.getOrThrow() >= 2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testObjectIdleTimeKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testObjectFreq(): Unit {
        // config get maxmemory-policy
        let client = redisClient.getOrThrow()
        let client2 = singleRedisClient.getOrThrow()
        let testObjectFreqKey1 = "testObjectFreqKey1"
        let testObjectFreqValue1 = "testObjectFreqValue1"
        var oldMaxMemoryPolicy = "noeviction"
        try {
            println("CONFIG GET maxmemory-policy volatile-lfu")
            let mapResult = client2.configGet("maxmemory-policy")
            println(mapResult)
            for ((k, v) in mapResult) {
                if (k == "maxmemory-policy") {
                    oldMaxMemoryPolicy = v
                }
            }

            // config get maxmemory-policy
            println("CONFIG SET maxmemory-policy volatile-lfu")
            var result = client.configSet("maxmemory-policy", "volatile-lfu")
            println(result)

            println("SET ${testObjectFreqKey1} ${testObjectFreqValue1}")
            result = client.set(testObjectFreqKey1, testObjectFreqValue1)
            println(result)

            println("GET ${testObjectFreqKey1}")
            var getResult = client.get(testObjectFreqKey1)
            println(getResult)

            println("OBJECT FREQ ${testObjectFreqKey1}")
            var freq = client.objectFreq(testObjectFreqKey1)
            println(freq.getOrThrow())
            @Assert(freq.getOrThrow() > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testObjectFreqKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                println("CONFIG SET maxmemory-policy ${oldMaxMemoryPolicy}")
                var result = client.configSet("maxmemory-policy", oldMaxMemoryPolicy)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }
}
