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
public class HashCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testHset(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HSET key value
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        try {
            client.del(testHashKey1)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HGET ${testHashKey1} ${testHashField1}")
            var getResult = client.hget(testHashKey1, testHashField1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue1)

            println("HGET ${testHashKey1} ${testHashField2}")
            getResult = client.hget(testHashKey1, testHashField2)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHsetWithMap(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HSET Map
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let hash = HashMap<String, String>()
        hash.add(testHashField1, testHashFieldValue1)
        hash.add(testHashField2, testHashFieldValue2)
        try {
            client.del(testHashKey1)

            println(
                "HSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}}"
            )
            var result = client.hset(testHashKey1, hash)
            println(result)
            @Assert(result, 2)

            println("HGET ${testHashKey1} ${testHashField1}")
            var getResult = client.hget(testHashKey1, testHashField1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue1)

            println("HGET ${testHashKey1} ${testHashField2}")
            getResult = client.hget(testHashKey1, testHashField2)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHget(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HGET
        let testHashKey1 = "testHashKey1"
        let testNotExistHashKey1 = "testNotExistHashKey1"
        let testNotExistField1 = "testNotExistField1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        try {
            client.del(testNotExistHashKey1)
            client.del(testHashKey1)
            println("HGET ${testNotExistHashKey1} ${testNotExistField1}")
            var getResult = client.hget(testNotExistHashKey1, testNotExistField1)
            if (let Some(getResult) <- getResult) {
                println(getResult)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HGET ${testHashKey1} ${testHashField1}")
            getResult = client.hget(testHashKey1, testHashField1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue1)

            println("HGET ${testHashKey1} ${testNotExistField1}")
            getResult = client.hget(testHashKey1, testNotExistField1)
            if (let Some(getResult) <- getResult) {
                println(getResult)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHmset(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HMSET Map
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let hash = HashMap<String, String>()
        hash.add(testHashField1, testHashFieldValue1)
        hash.add(testHashField2, testHashFieldValue2)
        try {
            client.del(testHashKey1)

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}}"
            )
            var result = client.hmset(testHashKey1, hash)
            println(result)
            @Assert(result, "OK")

            println("HGET ${testHashKey1} ${testHashField1}")
            var getResult = client.hget(testHashKey1, testHashField1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue1)

            println("HGET ${testHashKey1} ${testHashField2}")
            getResult = client.hget(testHashKey1, testHashField2)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testHashFieldValue2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHmget(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HMSET Map
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testNotExistField1 = "testNotExistField1"
        let hash = HashMap<String, String>()
        hash.add(testHashField1, testHashFieldValue1)
        hash.add(testHashField2, testHashFieldValue2)
        try {
            client.del(testHashKey1)

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}}"
            )
            var result = client.hmset(testHashKey1, hash)
            println(result)
            @Assert(result, "OK")

            println("HMGET ${testHashKey1} ${testHashField1} ${testHashField2} ${testNotExistField1}")
            var getResult = client.hmget(testHashKey1, testHashField1, testHashField2, testNotExistField1)
            println(getResult)
            @Assert(getResult.size, 3)
            @Assert(getResult[0].getOrThrow(), testHashFieldValue1)
            @Assert(getResult[1].getOrThrow(), testHashFieldValue2)

            if (let Some(simpleResult) <- getResult[2]) {
                println(simpleResult)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHincrBy(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HINCRBY
        let testHashKey1 = "testHashKey1"
        let testHincrByField1 = "testHincrByField1"
        let testHincrByFieldValue1 = 10
        let increment = 5

        let testHashKey2 = "testHashKey2"
        let testHincrByField2 = "testHincrByField2"
        try {
            client.del(testHashKey1)
            client.del(testHashKey2)

            println("HSET ${testHashKey1}  ${testHincrByField1} ${testHincrByFieldValue1}")
            var result = client.hset(testHashKey1, testHincrByField1, testHincrByFieldValue1.toString())
            println(result)
            @Assert(result, 1)

            println("HINCRBY ${testHashKey1}  ${testHincrByField1} ${testHincrByFieldValue1}")
            var incrByResult = client.hincrBy(testHashKey1, testHincrByField1, increment)
            println(incrByResult)
            @Assert(incrByResult, testHincrByFieldValue1 + increment)

            println("HINCRBY ${testHashKey2}  ${testHincrByField2} ${testHincrByFieldValue1}")
            incrByResult = client.hincrBy(testHashKey2, testHincrByField2, increment)
            println(incrByResult)
            @Assert(incrByResult, increment)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testHashKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHincrByFloat(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HINCRBYFLOAT
        let testHashKey1 = "testHashKey1"
        let testHincrByFloatField1 = "testHincrByFloatField1"
        let testHincrByFloatFieldValue1 = 10.50
        let increment1 = 0.1

        let testHincrByFloatField2 = "testHincrByFloatField2"
        let testHincrByFloatFieldValue2 = "5.0e3"
        let increment2 = 2.0e2

        let testHashKey2 = "testHashKey2"
        let testHincrByFloatField3 = "testHincrByFloatField3"
        let increment3 = 5.3e3
        try {
            client.del(testHashKey1)
            client.del(testHashKey2)

            println("HSET ${testHashKey1}  ${testHincrByFloatField1} ${testHincrByFloatFieldValue1}")
            var result = client.hset(testHashKey1, testHincrByFloatField1, testHincrByFloatFieldValue1.toString())
            println(result)
            @Assert(result, 1)

            println("HINCRBYFLOAT ${testHashKey1}  ${testHincrByFloatField1} ${increment1}")
            var incrByResult = client.hincrByFloat(testHashKey1, testHincrByFloatField1, increment1)
            println(incrByResult)
            @Assert(incrByResult, testHincrByFloatFieldValue1 + increment1)

            println("HSET ${testHashKey1}  ${testHincrByFloatField2} ${testHincrByFloatFieldValue2}")
            result = client.hset(testHashKey1, testHincrByFloatField2, testHincrByFloatFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HINCRBYFLOAT ${testHashKey1}  ${testHincrByFloatField2} ${increment2}")
            incrByResult = client.hincrByFloat(testHashKey1, testHincrByFloatField2, increment2)
            println(incrByResult)
            @Assert(incrByResult, Float64.parse(testHincrByFloatFieldValue2) + increment2)

            println("HINCRBYFLOAT ${testHashKey2}  ${testHincrByFloatField3} ${increment3}")
            incrByResult = client.hincrByFloat(testHashKey2, testHincrByFloatField3, increment3)
            println(incrByResult)
            @Assert(incrByResult, increment3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testHashKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHexists(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HEXISTS
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testNotExistField2 = "testNotExistField2"
        try {
            client.del(testHashKey1)

            println("HEXISTS ${testHashKey1} ${testHashField1}")
            var exist = client.hexists(testHashKey1, testHashField1)
            println(exist)
            @Assert(exist, false)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HEXISTS ${testHashKey1} ${testHashField1}")
            exist = client.hexists(testHashKey1, testHashField1)
            println(exist)
            @Assert(exist, true)

            println("HEXISTS ${testHashKey1} ${testNotExistField2}")
            exist = client.hexists(testHashKey1, testNotExistField2)
            println(exist)
            @Assert(exist, false)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHdel(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HDEL hash key1 key2 ...
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashNotExistField3 = "testHashNotExistField3"
        try {
            client.del(testHashKey1)

            println("HDEL ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var deleteCount = client.hdel(testHashKey1, testHashField1, testHashField2)
            println(deleteCount)
            @Assert(deleteCount, 0)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            var hmgetResult = client.hmget(testHashKey1, testHashField1, testHashField2)
            println(hmgetResult)
            @Assert(hmgetResult.size, 2)
            @Assert(hmgetResult[0].getOrThrow(), testHashFieldValue1)
            @Assert(hmgetResult[1].getOrThrow(), testHashFieldValue2)

            println("HDEL ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            deleteCount = client.hdel(testHashKey1, testHashField1, testHashField2, testHashNotExistField3)
            println(deleteCount)
            @Assert(deleteCount, 2)

            println("HGET ${testHashKey1} ${testHashField1}")
            var getResult = client.hget(testHashKey1, testHashField1)
            if (let Some(getResult) <- getResult) {
                println(getResult)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            println("HGET ${testHashKey1} ${testHashField2}")
            getResult = client.hget(testHashKey1, testHashField2)
            if (let Some(getResult) <- getResult) {
                println(getResult)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHlen(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HLEN hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        try {
            client.del(testHashKey1)

            println("HLEN ${testHashKey1}")
            var fieldCount = client.hlen(testHashKey1)
            println(fieldCount)
            @Assert(fieldCount, 0)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HLEN ${testHashKey1}")
            fieldCount = client.hlen(testHashKey1)
            println(fieldCount)
            @Assert(fieldCount, 1)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HLEN ${testHashKey1}")
            fieldCount = client.hlen(testHashKey1)
            println(fieldCount)
            @Assert(fieldCount, 2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHkeys(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HKEYS hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        try {
            client.del(testHashKey1)

            println("HKEYS ${testHashKey1}")
            var keySet = client.hkeys(testHashKey1)
            println(keySet)
            @Assert(keySet.size, 0)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HKEYS ${testHashKey1}")
            keySet = client.hkeys(testHashKey1)
            println(keySet)
            @Assert(keySet.size, 1)
            @Assert(keySet.contains(testHashField1), true)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HKEYS ${testHashKey1}")
            keySet = client.hkeys(testHashKey1)
            println(keySet)
            @Assert(keySet.size, 2)
            @Assert(keySet.contains(testHashField1), true)
            @Assert(keySet.contains(testHashField2), true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHvals(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HVALS hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        try {
            client.del(testHashKey1)

            println("HVALS ${testHashKey1}")
            var values = client.hvals(testHashKey1)
            println(values)
            @Assert(values.size, 0)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HVALS ${testHashKey1}")
            values = client.hvals(testHashKey1)
            println(values)
            @Assert(values.size, 1)
            @Assert(values.contains(testHashFieldValue1), true)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HVALS ${testHashKey1}")
            values = client.hvals(testHashKey1)
            println(values)
            @Assert(values.size, 2)
            @Assert(values.contains(testHashFieldValue1), true)
            @Assert(values.contains(testHashFieldValue2), true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHgetAll(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HGETALL hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        try {
            client.del(testHashKey1)

            println("HGETALL ${testHashKey1}")
            var keyValues = client.hgetAll(testHashKey1)
            println(keyValues)
            @Assert(keyValues.size, 0)

            println("HSET ${testHashKey1}  ${testHashField1} ${testHashFieldValue1}")
            var result = client.hset(testHashKey1, testHashField1, testHashFieldValue1)
            println(result)
            @Assert(result, 1)

            println("HGETALL ${testHashKey1}")
            keyValues = client.hgetAll(testHashKey1)
            println(keyValues)
            @Assert(keyValues.size, 1)
            @Assert(keyValues.get(testHashField1).getOrThrow(), testHashFieldValue1)

            println("HSET ${testHashKey1}  ${testHashField2} ${testHashFieldValue2}")
            result = client.hset(testHashKey1, testHashField2, testHashFieldValue2)
            println(result)
            @Assert(result, 1)

            println("HGETALL ${testHashKey1}")
            keyValues = client.hgetAll(testHashKey1)
            println(keyValues)
            @Assert(keyValues.size, 2)
            @Assert(keyValues.get(testHashField1).getOrThrow(), testHashFieldValue1)
            @Assert(keyValues.get(testHashField2).getOrThrow(), testHashFieldValue2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHrandfield(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HRANGFIELD hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashField3 = "testHashField3"
        let testHashFieldValue3 = "testHashFieldValue3"
        let testHashField4 = "testHashField4"
        let testHashFieldValue4 = "testHashFieldValue4"
        let testHashField5 = "testHashField5"
        let testHashFieldValue5 = "testHashFieldValue5"

        let fieldValueMap = HashMap<String, String>()
        fieldValueMap.add(testHashField1, testHashFieldValue1)
        fieldValueMap.add(testHashField2, testHashFieldValue2)
        fieldValueMap.add(testHashField3, testHashFieldValue3)
        fieldValueMap.add(testHashField4, testHashFieldValue4)
        fieldValueMap.add(testHashField5, testHashFieldValue5)

        let fieldSet = HashSet<String>()
        fieldSet.add(testHashField1)
        fieldSet.add(testHashField2)
        fieldSet.add(testHashField3)
        fieldSet.add(testHashField4)
        fieldSet.add(testHashField5)
        try {
            client.del(testHashKey1)

            println("HRANGFIELD ${testHashKey1}")
            var field = client.hrandfield(testHashKey1)
            if (let Some(value) <- field) {
                println(field)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}, ${testHashField3}=${testHashFieldValue3}, ${testHashField4}=${testHashFieldValue4}, ${testHashField5}=${testHashFieldValue5}}"
            )
            let hmsetResult = client.hmset(testHashKey1, fieldValueMap)
            println(hmsetResult)

            println("HRANGFIELD ${testHashKey1}")
            field = client.hrandfield(testHashKey1)
            if (let Some(field) <- field) {
                println(field)
                @Assert(fieldSet.contains(field))
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHrandfieldWithCount(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HRANGFIELD hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashField3 = "testHashField3"
        let testHashFieldValue3 = "testHashFieldValue3"
        let testHashField4 = "testHashField4"
        let testHashFieldValue4 = "testHashFieldValue4"
        let testHashField5 = "testHashField5"
        let testHashFieldValue5 = "testHashFieldValue5"

        let fieldValueMap = HashMap<String, String>()
        fieldValueMap.add(testHashField1, testHashFieldValue1)
        fieldValueMap.add(testHashField2, testHashFieldValue2)
        fieldValueMap.add(testHashField3, testHashFieldValue3)
        fieldValueMap.add(testHashField4, testHashFieldValue4)
        fieldValueMap.add(testHashField5, testHashFieldValue5)

        let fieldSet = HashSet<String>()
        fieldSet.add(testHashField1)
        fieldSet.add(testHashField2)
        fieldSet.add(testHashField3)
        fieldSet.add(testHashField4)
        fieldSet.add(testHashField5)
        try {
            client.del(testHashKey1)

            println("HRANGFIELD ${testHashKey1} 3")
            var fields = client.hrandfield(testHashKey1, 3)
            println(fields)
            @Assert(fields.isEmpty())

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}, ${testHashField3}=${testHashFieldValue3}, ${testHashField4}=${testHashFieldValue4}, ${testHashField5}=${testHashFieldValue5}}"
            )
            let hmsetResult = client.hmset(testHashKey1, fieldValueMap)
            println(hmsetResult)

            println("HRANGFIELD ${testHashKey1} 3")
            fields = client.hrandfield(testHashKey1, 3)
            @Assert(fields.size, 3)
            for (field in fields) {
                println(field)
                @Assert(fieldSet.contains(field))
            }

            println("HRANGFIELD ${testHashKey1} 10")
            fields = client.hrandfield(testHashKey1, 10)
            @Assert(fields.size, 5)
            for (field in fields) {
                println(field)
                @Assert(fieldSet.contains(field))
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHrandfieldWithValues(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HRANGFIELD hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashField3 = "testHashField3"
        let testHashFieldValue3 = "testHashFieldValue3"
        let testHashField4 = "testHashField4"
        let testHashFieldValue4 = "testHashFieldValue4"
        let testHashField5 = "testHashField5"
        let testHashFieldValue5 = "testHashFieldValue5"

        let fieldValueMap = HashMap<String, String>()
        fieldValueMap.add(testHashField1, testHashFieldValue1)
        fieldValueMap.add(testHashField2, testHashFieldValue2)
        fieldValueMap.add(testHashField3, testHashFieldValue3)
        fieldValueMap.add(testHashField4, testHashFieldValue4)
        fieldValueMap.add(testHashField5, testHashFieldValue5)
        try {
            client.del(testHashKey1)

            println("HRANGFIELD ${testHashKey1} 3")
            var keyValueTupleList = client.hrandfieldWithValues(testHashKey1, 3)
            if (keyValueTupleList.isEmpty()) {
                println("(Empty List)")
            } else {
                for ((k, v) in keyValueTupleList) {
                    print(" (${k}, ${v}) ")
                }
            }
            println()
            @Assert(keyValueTupleList.isEmpty())

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}, ${testHashField3}=${testHashFieldValue3}, ${testHashField4}=${testHashFieldValue4}, ${testHashField5}=${testHashFieldValue5}}"
            )
            let hmsetResult = client.hmset(testHashKey1, fieldValueMap)
            println(hmsetResult)

            println("HRANGFIELD ${testHashKey1} 3")
            keyValueTupleList = client.hrandfieldWithValues(testHashKey1, 3)
            if (keyValueTupleList.isEmpty()) {
                println("(Empty List)")
            } else {
                for ((k, v) in keyValueTupleList) {
                    print(" (${k}, ${v}) ")
                    @Assert(fieldValueMap.get(k).getOrThrow(), v)
                }
            }
            println()
            @Assert(keyValueTupleList.size, 3)

            println("HRANGFIELD ${testHashKey1} 10")
            keyValueTupleList = client.hrandfieldWithValues(testHashKey1, 10)
            if (keyValueTupleList.isEmpty()) {
                println("(Empty List)")
            } else {
                for ((k, v) in keyValueTupleList) {
                    print(" (${k}, ${v}) ")
                    @Assert(fieldValueMap.get(k).getOrThrow(), v)
                }
            }
            println()
            @Assert(keyValueTupleList.size, 5)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHscan(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 HSCAN hash
        let testScanHashKey1 = "testScanHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashField3 = "testHashField3"
        let testHashFieldValue3 = "testHashFieldValue3"
        let testHashField4 = "testHashField4"
        let testHashFieldValue4 = "testHashFieldValue4"
        let testHashField5 = "testHashField5"
        let testHashFieldValue5 = "testHashFieldValue5"

        let fieldValueMap = HashMap<String, String>()
        fieldValueMap.add(testHashField1, testHashFieldValue1)
        fieldValueMap.add(testHashField2, testHashFieldValue2)
        fieldValueMap.add(testHashField3, testHashFieldValue3)
        fieldValueMap.add(testHashField4, testHashFieldValue4)
        fieldValueMap.add(testHashField5, testHashFieldValue5)
        try {
            client.del(testScanHashKey1)

            println("HSCAN ${testScanHashKey1} 0")
            var (cursor, stringTupleList) = client.hscan(testScanHashKey1, "0")
            if (stringTupleList.isEmpty()) {
                println("(${cursor}, (Empty List))")
            } else {
                println("${cursor}")
                for ((k, v) in stringTupleList) {
                    print(" (${k}, ${v}) ")
                }
            }
            println()
            @Assert(stringTupleList.isEmpty())

            println(
                "HMSET ${testScanHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}, ${testHashField3}=${testHashFieldValue3}, ${testHashField4}=${testHashFieldValue4}, ${testHashField5}=${testHashFieldValue5}}"
            )
            let hmsetResult = client.hmset(testScanHashKey1, fieldValueMap)
            println(hmsetResult)

            println("HSCAN ${testScanHashKey1} 0")
            (cursor, stringTupleList) = client.hscan(testScanHashKey1, "0")
            if (stringTupleList.isEmpty()) {
                println("(${cursor}, (Empty List))")
            } else {
                println("${cursor}")
                for ((k, v) in stringTupleList) {
                    print(" (${k}, ${v}) ")
                }

                for ((k, v) in stringTupleList) {
                    @Assert(fieldValueMap.get(k).getOrThrow(), v)
                }
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testScanHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHscanWithScanParams(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 HSCAN hash
        let testScanHashKey1 = "testScanHashKey1"
        let key1 = "key1"
        let value1 = "value1"
        let key2 = "key2"
        let value2 = "value2"
        let key3 = "key3"
        let value3 = "value3"
        let field1 = "field1"
        let fieldValue1 = "fieldValue1"
        let field2 = "field2"
        let fieldValue2 = "fieldValue2"

        let allFieldValueMap = HashMap<String, String>()
        allFieldValueMap.add(key1, value1)
        allFieldValueMap.add(key2, value2)
        allFieldValueMap.add(key3, value3)
        allFieldValueMap.add(field1, fieldValue1)
        allFieldValueMap.add(field2, fieldValue2)

        let keyMatchMap = HashMap<String, String>()
        keyMatchMap.add(key1, value1)
        keyMatchMap.add(key2, value2)
        keyMatchMap.add(key3, value3)

        try {
            client.del(testScanHashKey1)

            println("HSCAN ${testScanHashKey1} 0")
            var (cursor, stringTupleList) = client.hscan(testScanHashKey1, "0")
            if (stringTupleList.isEmpty()) {
                println("(${cursor}, (Empty List))")
            } else {
                println("${cursor}")
                for ((k, v) in stringTupleList) {
                    print(" (${k}, ${v}) ")
                }
            }
            println()
            @Assert(stringTupleList.isEmpty())

            println(
                "HMSET ${testScanHashKey1}  MAP{${key1}=${value1}, ${key2}=${value2}, ${key3}=${value3}, ${field1}=${fieldValue1}, ${field2}=${fieldValue2}}"
            )
            let hmsetResult = client.hmset(testScanHashKey1, allFieldValueMap)
            println(hmsetResult)

            println("HSCAN ${testScanHashKey1} 0 MATCH key*")
            (cursor, stringTupleList) = client.hscan(testScanHashKey1, "0", ScanParams().Match("key*"))
            if (stringTupleList.isEmpty()) {
                println("(${cursor}, (Empty List))")
            } else {
                println("${cursor}")
                for ((k, v) in stringTupleList) {
                    print(" (${k}, ${v}) ")
                }

                for ((k, v) in stringTupleList) {
                    @Assert(keyMatchMap.get(k).getOrThrow(), v)
                }
            }
            println()

            println("HSCAN ${testScanHashKey1} 0 MATCH key* count 1")
            (cursor, stringTupleList) = client.hscan(testScanHashKey1, "0", ScanParams().Match("key*").count(1))
            if (stringTupleList.isEmpty()) {
                println("(${cursor}, (Empty List))")
            } else {
                println("${cursor}")
                for ((k, v) in stringTupleList) {
                    print(" (${k}, ${v}) ")
                }

                for ((k, v) in stringTupleList) {
                    @Assert(keyMatchMap.get(k).getOrThrow(), v)
                }
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testScanHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testHstrlen(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 HSCAN hash
        let testHashKey1 = "testHashKey1"
        let testHashField1 = "testHashField1"
        let testHashFieldValue1 = "testHashFieldValue1"
        let testHashField2 = "testHashField2"
        let testHashFieldValue2 = "testHashFieldValue2"
        let testHashField3 = "testHashField3"
        let testHashFieldValue3 = "testHashFieldValue3"

        let testNotExistHashKey1 = "testNotExistHashKey1"
        let notExistFiled1 = "notExistFiled1"

        let fieldValueMap = HashMap<String, String>()
        fieldValueMap.add(testHashField1, testHashFieldValue1)
        fieldValueMap.add(testHashField2, testHashFieldValue2)
        fieldValueMap.add(testHashField3, testHashFieldValue3)
        try {
            client.del(testHashKey1)
            client.del(testNotExistHashKey1)

            println(
                "HMSET ${testHashKey1}  MAP{${testHashField1}=${testHashFieldValue1}, ${testHashField2}=${testHashFieldValue2}, ${testHashField3}=${testHashFieldValue3}}"
            )
            let hmsetResult = client.hmset(testHashKey1, fieldValueMap)
            println(hmsetResult)

            println("HSTRLEN ${testHashKey1} ${testHashField1}")
            var length = client.hstrlen(testHashKey1, testHashField1)
            println(length)
            @Assert(testHashFieldValue1.size, length)

            println("HSTRLEN ${testHashKey1} ${testHashField2}")
            length = client.hstrlen(testHashKey1, testHashField1)
            println(length)
            @Assert(testHashFieldValue2.size, length)

            println("HSTRLEN ${testHashKey1} ${testHashField3}")
            length = client.hstrlen(testHashKey1, testHashField3)
            println(length)
            @Assert(testHashFieldValue3.size, length)

            println("HSTRLEN ${testHashKey1} ${notExistFiled1}")
            length = client.hstrlen(testHashKey1, notExistFiled1)
            println(length)
            @Assert(0, length)

            println("HSTRLEN ${testNotExistHashKey1} ${notExistFiled1}")
            length = client.hstrlen(testNotExistHashKey1, notExistFiled1)
            println(length)
            @Assert(0, length)

            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testHashKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }
}
