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
public class StringCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testSet(): Unit {
        let client = redisClient.getOrThrow()
        let testSetKey1 = "testSetKey1"
        let testSetValue1 = "testSetValue1"
        let testSetKey2 = "testSetKey2"
        let testSetValue2 = "testSetValue2"
        let testSetValueOverride1 = "testSetValueOverride1"
        let testSetValueOverride2 = "testSetValueOverride2"
        let testLongStringKey = "testLongStringKey"
        try {
            println("SET ${testSetKey1} ${testSetValue1}")
            var setResult = client.set(testSetKey1, testSetValue1)
            println(setResult)
            @Assert(setResult, "OK")

            println("GET ${testSetKey1}")
            var getResult = client.get(testSetKey1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetValue1)

            println("SET ${testSetKey2} ${testSetValue2}")
            setResult = client.set(testSetKey2, testSetValue2)
            @Assert(setResult, "OK")

            println("GET ${testSetKey2}")
            getResult = client.get(testSetKey2)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetValue2)

            // 测试覆盖
            println("SET ${testSetKey1} ${testSetValueOverride1}")
            setResult = client.set(testSetKey1, testSetValueOverride1)
            println(setResult)
            @Assert(setResult, "OK")

            println("GET ${testSetKey1}")
            getResult = client.get(testSetKey1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetValueOverride1)

            println("SET ${testSetKey2} ${testSetValueOverride2}")
            setResult = client.set(testSetKey2, testSetValueOverride2)
            @Assert(setResult, "OK")

            println("GET ${testSetKey2}")
            getResult = client.get(testSetKey2)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetValueOverride2)

            // 测试长字符串
            let longString = TestUtils.generateLengthedString(65536)
            println("SET ${testLongStringKey} ...${longString.size} lengthed string")
            setResult = client.set(testLongStringKey, longString)
            println(setResult)
            @Assert(setResult, "OK")

            println("GET ${testLongStringKey}")
            getResult = client.get(testLongStringKey)
            println("The lenght of `get testLongStringKey` result:  ${getResult.getOrThrow().size}")
            @Assert(getResult, longString)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testSetKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testLongStringKey)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithNx(): Unit {
        let client = redisClient.getOrThrow()

        // 测试 set NX
        let testSetNxKey1 = "testSetNxKey1"
        let testSetNxValue1 = "testSetNxValue1"
        try {
            client.del(testSetNxKey1)

            println("SET ${testSetNxKey1}  ${testSetNxValue1} NX")
            let result = client.set(testSetNxKey1, "testSetNxValue1", SetParams().nx())
            @Assert(result, "OK")

            println("GET ${testSetNxKey1}")
            var getResult = client.get(testSetNxKey1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetNxValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetNxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithXx(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set XX, key不存在的情况
        let testSetXxKey1 = "testSetXxKey1"
        let testSetXxValue1 = "testSetXxValue1"
        try {
            client.del(testSetXxKey1)

            println("SET ${testSetXxKey1}  ${testSetXxValue1} XX")
            let result = client.set(testSetXxKey1, testSetXxValue1, SetParams().xx())
            if (let Some(result) <- result) {
                println(result)
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            println("GET ${testSetXxKey1}")
            var getResult = client.get(testSetXxKey1)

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
                client.del(testSetXxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }

        // 测试 set XX，key存在的情况
        try {
            client.del(testSetXxKey1)

            client.set(testSetXxKey1, testSetXxValue1)

            println("SET ${testSetXxKey1}  ${testSetXxValue1} XX")
            let result = client.set(testSetXxKey1, testSetXxValue1, SetParams().xx())
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("GET ${testSetXxKey1}")
            var getResult = client.get(testSetXxKey1)

            if (let Some(getResult) <- getResult) {
                println(getResult)
                @Assert(getResult, testSetXxValue1)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetXxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithExSeconds(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetExKey1 = "testSetExKey1"
        let testSetExValue1 = "testSetExValue1"
        try {
            client.del(testSetExKey1)

            println("SET ${testSetExKey1}  ${testSetExValue1} EX 300")
            let result = client.set(testSetExKey1, testSetExValue1, SetParams().ex(300))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetExKey1}")
            var ttl = client.ttl(testSetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithExDuration(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetExKey1 = "testSetExKey1"
        let testSetExValue1 = "testSetExValue1"
        try {
            client.del(testSetExKey1)

            println("SET ${testSetExKey1}  ${testSetExValue1} EX 300")
            let result = client.set(testSetExKey1, testSetExValue1, SetParams().ex(Duration.second * 300))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetExKey1}")
            var ttl = client.ttl(testSetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithPxDuration(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxKey1 = "testSetPxKey1"
        let testSetPxValue1 = "testSetPxValue1"
        try {
            client.del(testSetPxKey1)

            println("SET ${testSetPxKey1}  ${testSetPxValue1} EX 300")
            let result = client.set(testSetPxKey1, testSetPxValue1, SetParams().px(Duration.millisecond * 300 * 1000))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxKey1}")
            var ttl = client.ttl(testSetPxKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithPxSeconds(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxKey1 = "testSetPxKey1"
        let testSetPxValue1 = "testSetPxValue1"
        try {
            client.del(testSetPxKey1)

            println("SET ${testSetPxKey1}  ${testSetPxValue1} EX 300")
            let result = client.set(testSetPxKey1, testSetPxValue1, SetParams().px(300 * 1000))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxKey1}")
            var ttl = client.ttl(testSetPxKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithExAtDateTime(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxAtKey1 = "testSetPxAtKey1"
        let testSetPxAtValue1 = "testSetPxAtValue1"
        try {
            client.del(testSetPxAtValue1)

            println("SET ${testSetPxAtKey1}  ${testSetPxAtValue1} EXAT 300")
            let result = client.set(testSetPxAtKey1, testSetPxAtValue1, SetParams().exAt(DateTime.now().addSeconds(500))
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxAtKey1}")
            var ttl = client.ttl(testSetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithExAtTimeStamp(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxAtKey1 = "testSetPxAtKey1"
        let testSetPxAtValue1 = "testSetPxAtValue1"
        try {
            client.del(testSetPxAtValue1)

            println("SET ${testSetPxAtKey1}  ${testSetPxAtValue1} EXAT 300")
            let result = client.set(
                testSetPxAtKey1,
                testSetPxAtValue1,
                SetParams().exAt(DateTime.now().addSeconds(500).toUnixTimeStamp().toSeconds())
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxAtKey1}")
            var ttl = client.ttl(testSetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithPxAtDateTime(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxAtKey1 = "testSetPxAtKey1"
        let testSetPxAtValue1 = "testSetPxAtValue1"
        try {
            client.del(testSetPxAtValue1)

            println("SET ${testSetPxAtKey1}  ${testSetPxAtValue1} EX 300")
            let result = client.set(testSetPxAtKey1, testSetPxAtValue1, SetParams().pxAt(DateTime.now().addSeconds(500))
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxAtKey1}")
            var ttl = client.ttl(testSetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithPxAtTimeStamp(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetPxAtKey1 = "testSetPxAtKey1"
        let testSetPxAtValue1 = "testSetPxAtValue1"
        try {
            client.del(testSetPxAtValue1)

            println("SET ${testSetPxAtKey1}  ${testSetPxAtValue1} EX 300")
            let result = client.set(
                testSetPxAtKey1,
                testSetPxAtValue1,
                SetParams().pxAt(DateTime.now().addSeconds(500).toUnixTimeStamp().toMilliseconds())
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetPxAtKey1}")
            var ttl = client.ttl(testSetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetWithKeepTtl(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 set EX
        let testSetKeepTtlKey1 = "testSetKeepTtlKey1"
        let testSetKeepTtlValue1 = "testSetKeepTtlValue1"
        try {
            client.del(testSetKeepTtlKey1)

            println("SET ${testSetKeepTtlKey1}  ${testSetKeepTtlValue1} EX 300")
            var result = client.set(testSetKeepTtlKey1, testSetKeepTtlValue1, SetParams().ex(700))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            result = client.set(testSetKeepTtlKey1, testSetKeepTtlValue1 + "abcde", SetParams().keepttl())
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, "OK")
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testSetKeepTtlKey1}")
            var ttl = client.ttl(testSetKeepTtlKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 700) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetKeepTtlKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGet(): Unit {
        let client = redisClient.getOrThrow()
        // 测试获取不存在的Key
        let testNotExistKey1 = "testNotExistKey1"
        try {
            client.del(testNotExistKey1)

            println("GET ${testNotExistKey1}")
            var result = client.get(testNotExistKey1)
            if (let Some(result) <- result) {
                println(result)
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
                client.del(testNotExistKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }

        let testExistKey1 = "testExistKey1"
        let testExistValue1 = "testExistValue1"
        try {
            client.del(testExistKey1)
            println("SET ${testExistKey1}  ${testExistValue1}")
            let setResult = client.set(testExistKey1, testExistValue1)
            println(setResult)
            @Assert(setResult, "OK")

            println("GET ${testExistKey1}")
            var getResult = client.get(testExistKey1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testExistValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testNotExistKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetGet(): Unit {
        let client = redisClient.getOrThrow()

        let testSetGetKey1 = "testSetGetKey1"
        let testSetGetValue1 = "testSetGetValue1"
        let testSetGetNewValue1 = "testSetGetNewValue1"
        try {
            client.del(testSetGetKey1)
            println("SET ${testSetGetKey1}  ${testSetGetValue1} get")
            var setResult = client.setGet(testSetGetKey1, testSetGetValue1)
            if (let Some(result) <- setResult) {
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            println("SET ${testSetGetKey1}  ${testSetGetValue1} get")
            setResult = client.setGet(testSetGetKey1, testSetGetNewValue1)
            if (let Some(result) <- setResult) {
                println(result)
                @Assert(true)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetGetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetGetWithXx(): Unit {
        let client = redisClient.getOrThrow()

        let testSetGetKey1 = "testSetGetKey1"
        let testSetGetValue1 = "testSetGetValue1"
        let testSetGetNewValue1 = "testSetGetNewValue1"
        try {
            client.del(testSetGetKey1)
            println("SET ${testSetGetKey1}  ${testSetGetValue1} get xx")
            var setResult = client.setGet(testSetGetKey1, testSetGetValue1, SetParams().xx())
            if (let Some(result) <- setResult) {
                @Assert(false)
            } else {
                println("nil")
                @Assert(true)
            }

            client.setGet(testSetGetKey1, testSetGetValue1)

            println("SET ${testSetGetKey1}  ${testSetGetValue1} get xx")
            setResult = client.setGet(testSetGetKey1, testSetGetNewValue1, SetParams().xx())
            if (let Some(result) <- setResult) {
                println(result)
                @Assert(true)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetGetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetDel(): Unit {
        let client = redisClient.getOrThrow()

        let testGetDelKey1 = "testGetDelKey1"
        let testGetDelValue1 = "testGetDelValue1"
        try {
            client.del(testGetDelKey1)
            println("SET ${testGetDelKey1}  ${testGetDelValue1}")
            var setResult = client.set(testGetDelKey1, testGetDelValue1)
            println(setResult)
            @Assert(setResult, "OK")

            client.setGet(testGetDelKey1, testGetDelValue1)

            println("GETDEL ${testGetDelKey1}")
            var getResult = client.getDel(testGetDelKey1)
            if (let Some(result) <- getResult) {
                println(result)
                @Assert(result, testGetDelValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("GET ${testGetDelKey1}")
            getResult = client.getDel(testGetDelKey1)
            if (let Some(result) <- getResult) {
                println(result)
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
                client.del(testGetDelKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithExSeconds(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX EX 300
        let testGetExKey1 = "testGetExKey1"
        let testGetExValue1 = "testGetExValue1"
        try {
            client.del(testGetExKey1)
            client.set(testGetExKey1, testGetExValue1)

            println("GETEX ${testGetExKey1}  ${testGetExValue1} EX 300")
            let result = client.getEx(testGetExKey1, GetExParams().ex(300))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetExValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetExKey1}")
            var ttl = client.ttl(testGetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithExDuration(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX EX Duration.second * 300
        let testGetExKey1 = "testGetExKey1"
        let testGetExValue1 = "testGetExValue1"
        try {
            client.del(testGetExKey1)
            client.set(testGetExKey1, testGetExValue1)

            println("GETEX ${testGetExKey1}  ${testGetExValue1} EX Duration.second * 300")
            let result = client.getEx(testGetExKey1, GetExParams().ex(Duration.second * 300))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetExValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetExKey1}")
            var ttl = client.ttl(testGetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithPxDuration(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX PX Duration.millisecond * 300 * 1000
        let testGetPxKey1 = "testGetPxKey1"
        let testGetPxValue1 = "testGetPxValue1"
        try {
            client.del(testGetPxKey1)
            client.set(testGetPxKey1, testGetPxValue1)

            println("GETEX ${testGetPxKey1}  ${testGetPxValue1} PX Duration.millisecond * 300 * 1000")
            let result = client.getEx(testGetPxKey1, GetExParams().px(Duration.millisecond * 300 * 1000))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxKey1}")
            var ttl = client.ttl(testGetPxKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithPxSeconds(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX PX 3000000
        let testGetPxKey1 = "testGetPxKey1"
        let testGetPxValue1 = "testGetPxValue1"
        try {
            client.del(testGetPxKey1)
            client.set(testGetPxKey1, testGetPxValue1)

            println("GETEX ${testGetPxKey1}  ${testGetPxValue1} PX 3000000")
            let result = client.getEx(testGetPxKey1, GetExParams().px(300 * 1000))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxKey1}")
            var ttl = client.ttl(testGetPxKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithExAtDateTime(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX EXAT DATETIME
        let testGetPxAtKey1 = "testGetPxAtKey1"
        let testGetPxAtValue1 = "testGetPxAtValue1"
        try {
            client.del(testGetPxAtKey1)
            client.set(testGetPxAtKey1, testGetPxAtValue1)

            println("GETEX ${testGetPxAtKey1}  ${testGetPxAtValue1} EXAT DATETIME")
            let result = client.getEx(testGetPxAtKey1, GetExParams().exAt(DateTime.now().addSeconds(500)))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxAtValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxAtKey1}")
            var ttl = client.ttl(testGetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithExAtTimeStamp(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX EXAT TIMESTAMP
        let testGetPxAtKey1 = "testGetPxAtKey1"
        let testGetPxAtValue1 = "testGetPxAtValue1"
        try {
            client.del(testGetPxAtKey1)
            client.set(testGetPxAtKey1, testGetPxAtValue1)

            println("GETEX ${testGetPxAtKey1}  ${testGetPxAtValue1} EXAT TIMESTAMP")
            let result = client.getEx(
                testGetPxAtKey1,
                GetExParams().exAt(DateTime.now().addSeconds(500).toUnixTimeStamp().toSeconds())
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxAtValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxAtKey1}")
            var ttl = client.ttl(testGetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithPxAtDateTime(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX PXAT DateTime
        let testGetPxAtKey1 = "testGetPxAtKey1"
        let testGetPxAtValue1 = "testGetPxAtValue1"
        try {
            client.del(testGetPxAtKey1)
            client.set(testGetPxAtKey1, testGetPxAtValue1)

            println("GETEX ${testGetPxAtKey1}  ${testGetPxAtValue1} PXAT DateTime")
            let result = client.getEx(testGetPxAtKey1, GetExParams().pxAt(DateTime.now().addSeconds(500)))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxAtValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxAtKey1}")
            var ttl = client.ttl(testGetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithPxAtTimeStamp(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX PXAT TimeStamp
        let testGetPxAtKey1 = "testGetPxAtKey1"
        let testGetPxAtValue1 = "testGetPxAtValue1"
        try {
            client.del(testGetPxAtKey1)
            client.set(testGetPxAtKey1, testGetPxAtValue1)

            println("GETEX ${testGetPxAtKey1}  ${testGetPxAtValue1} PXAT TimeStamp")
            let result = client.getEx(
                testGetPxAtKey1,
                GetExParams().pxAt(DateTime.now().addSeconds(500).toUnixTimeStamp().toMilliseconds())
            )
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetPxAtValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetPxAtKey1}")
            var ttl = client.ttl(testGetPxAtKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 500) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetPxAtKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetWithPersist(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETEX PERSIST
        let testGetWithPersistKey1 = "testGetWithPersistKey1"
        let testGetWithPersistValue1 = "testGetWithPersistValue1"
        try {
            client.del(testGetWithPersistKey1)
            client.set(testGetWithPersistKey1, testGetWithPersistValue1)

            println("GETEX ${testGetWithPersistKey1}  ${testGetWithPersistValue1} PERSIST")
            var result = client.getEx(testGetWithPersistKey1, GetExParams().ex(700))
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetWithPersistValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            result = client.getEx(testGetWithPersistKey1, GetExParams().persist())
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, testGetWithPersistValue1)
            } else {
                println("nil")
                @Assert(false)
            }

            println("ttl ${testGetWithPersistKey1}")
            var ttl = client.ttl(testGetWithPersistKey1)
            println(ttl)

            if (ttl == -1) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetWithPersistKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetRange(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 SETRANGE
        let testSetRangeKey1 = "testSetRangeKey1"
        let previewValue = "Hello, World"
        let setRangeValue = "Redis"
        let updateValue = "Hello, Redis"
        try {
            client.del(testSetRangeKey1)
            client.set(testSetRangeKey1, previewValue)

            println("SETRANGE ${testSetRangeKey1}  7 ${setRangeValue}")
            var setRangeResult = client.setrange(testSetRangeKey1, 7, "Redis")

            var result = client.get(testSetRangeKey1)
            if (let Some(result) <- result) {
                println(result)
                @Assert(result, updateValue)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetRangeKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetRange(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 GETRANGE
        let testGetRangeKey1 = "testGetRangeKey1"
        let testGetRangeValue1 = "Hello, Redis"
        let getRangeValue = "Redis"
        try {
            client.del(testGetRangeKey1)
            client.set(testGetRangeKey1, testGetRangeValue1)

            println("GETRANGE ${testGetRangeKey1}  7 12")
            var getRangeResult = client.getrange(testGetRangeKey1, 7, 11)
            if (let Some(result) <- getRangeResult) {
                println(result)
                @Assert(result, getRangeValue)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetRangeKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testGetSet(): Unit {
        let client = redisClient.getOrThrow()
        let testGetSetKey1 = "testGetSetKey1"
        let oldValue = "oldTestSetGetValue1"
        let newValue = "newTestSetGetValue1"
        try {
            client.del(testGetSetKey1)
            client.set(testGetSetKey1, oldValue)

            println("GETSET ${testGetSetKey1} ${newValue}")
            let getSetResult = client.getSet(testGetSetKey1, newValue)
            if (let Some(result) <- getSetResult) {
                println(result)
                @Assert(result, oldValue)
            } else {
                println("nil")
                @Assert(false)
            }

            println("GET ${testGetSetKey1} ")
            let getResult = client.get(testGetSetKey1)
            if (let Some(result) <- getResult) {
                println(result)
                @Assert(result, newValue)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testGetSetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetnx(): Unit {
        let client = redisClient.getOrThrow()
        let testSetNxKey1 = "testGetSetNxKey1"
        let testSetNxValue1 = "testSetNxValue1"
        try {
            println("SETNX ${testSetNxKey1}  ${testSetNxValue1}")
            let result = client.setnx(testSetNxKey1, "testSetNxValue1")
            @Assert(result, 1)

            println("GET ${testSetNxKey1}")
            var getResult = client.get(testSetNxKey1)
            println(getResult.getOrThrow())
            @Assert(getResult.getOrThrow(), testSetNxValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetNxKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSetex(): Unit {
        let client = redisClient.getOrThrow()
        let testSetExKey1 = "testSetExKey1"
        let testSetExValue1 = "testSetExValue1"
        try {
            client.del(testSetExKey1)

            println("SETEX ${testSetExKey1}  300 ${testSetExValue1}")
            let result = client.setex(testSetExKey1, 300, testSetExValue1)
            @Assert(result, "OK")

            println("ttl ${testSetExKey1}")
            var ttl = client.ttl(testSetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 300) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testPsetex(): Unit {
        let client = redisClient.getOrThrow()
        let testSetExKey1 = "testSetExKey1"
        let testSetExValue1 = "testSetExValue1"
        try {
            client.del(testSetExKey1)

            println("SETEX ${testSetExKey1}  300 ${testSetExValue1}")
            let result = client.psetex(testSetExKey1, 600 * 1000, testSetExValue1)
            @Assert(result, "OK")

            println("ttl ${testSetExKey1}")
            var ttl = client.ttl(testSetExKey1)
            println(ttl)

            if (ttl > 0 && ttl <= 600) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSetExKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testMget(): Unit {
        let client = redisClient.getOrThrow()
        let testMgetKey1 = "{testMget}Key1"
        let testMgetValue1 = "testMgetValue1"
        let testMgetKey2 = "{testMget}Key2"
        let testMgetValue2 = "testMgetValue2"
        let testMgetNotExistKey1 = "{testMget}NotExistKey1"
        try {
            client.del(testMgetKey1)
            client.del(testMgetKey2)
            client.del(testMgetNotExistKey1)

            client.set(testMgetKey1, testMgetValue1)
            client.set(testMgetKey2, testMgetValue2)

            println("MGET ${testMgetKey1}  ${testMgetKey2} ${testMgetNotExistKey1}")
            let resultList: Array<?String> = client.mget(testMgetKey1, testMgetKey2, testMgetNotExistKey1)
            println(resultList)

            @Assert(resultList.size, 3)

            @Assert(resultList[0].getOrThrow(), testMgetValue1)
            @Assert(resultList[1].getOrThrow(), testMgetValue2)

            if (let Some(result) <- resultList[2]) {
                @Assert(false)
            } else {
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testMgetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testMgetKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testMset(): Unit {
        let client = redisClient.getOrThrow()
        let testMsetKey1 = "{testMset}Key1"
        let testMsetValue1 = "testMsetValue1"
        let testMsetKey2 = "{testMset}Key2"
        let testMsetValue2 = "testMsetValue2"
        let testMgetNotExistKey1 = "{testMset}NotExistKey1"
        try {
            client.del(testMsetKey1)
            client.del(testMsetKey2)
            client.del(testMgetNotExistKey1)

            println("MSET ${testMsetKey1} ${testMsetValue1} ${testMsetKey2} ${testMsetValue2}")
            let msetResult = client.mset(testMsetKey1, testMsetValue1, testMsetKey2, testMsetValue2)
            println(msetResult)
            @Assert(msetResult, "OK")

            println("MGET ${testMsetKey1}  ${testMsetKey2} ${testMgetNotExistKey1}")
            let resultList: Array<?String> = client.mget(testMsetKey1, testMsetKey2, testMgetNotExistKey1)
            println(resultList)

            @Assert(resultList.size, 3)

            @Assert(resultList[0].getOrThrow(), testMsetValue1)
            @Assert(resultList[1].getOrThrow(), testMsetValue2)

            if (let Some(result) <- resultList[2]) {
                @Assert(false)
            } else {
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testMsetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testMsetKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testMsetNx(): Unit {
        let client = redisClient.getOrThrow()
        let testExistKey1 = "{testMsetNx}ExistKey1"
        let testExistValue1 = "testExistValue1"
        let testMsetKey1 = "{testMsetNx}Key1"
        let testMsetValue1 = "testMsetValue1"
        let testMsetKey2 = "{testMsetNx}Key2"
        let testMsetValue2 = "testMsetValue2"
        let testMsetKey3 = "{testMsetNx}Key3"
        let testMsetValue3 = "testMsetValue3"
        let testMgetNotExistKey1 = "{testMsetNx}NotExistKey1"
        try {
            client.del(testExistKey1)
            client.del(testMsetKey1)
            client.del(testMsetKey2)
            client.del(testMsetKey3)
            client.del(testMgetNotExistKey1)
            client.set(testExistKey1, testExistValue1)

            // 测试msetnx 一个都不会执行
            println("MSET ${testMsetKey1} ${testMsetValue1} ${testExistKey1}, ${testMsetValue1}_append")
            let msetnxResult1 = client.msetnx(testMsetKey1, testMsetValue1, testExistKey1, "${testMsetValue1}_append")
            println(msetnxResult1)
            @Assert(msetnxResult1, 0)

            println("MSET ${testMsetKey1} ${testMsetValue1}")
            let msetnxResult2 = client.msetnx(testMsetKey2, testMsetValue2, testMsetKey3, testMsetValue3)
            println(msetnxResult2)
            @Assert(msetnxResult2, 1)

            println("MGET ${testMsetKey1}  ${testMsetKey2} ${testMsetKey3} ${testMgetNotExistKey1} ${testExistKey1}")
            let resultList: Array<?String> = client.mget(
                testMsetKey1,
                testMsetKey2,
                testMsetKey3,
                testMgetNotExistKey1,
                testExistKey1
            )
            println(resultList)

            @Assert(resultList.size, 5)

            if (let Some(result) <- resultList[0]) {
                @Assert(false)
            } else {
                @Assert(true)
            }

            @Assert(resultList[1].getOrThrow(), testMsetValue2)
            @Assert(resultList[2].getOrThrow(), testMsetValue3)

            if (let Some(result) <- resultList[3]) {
                @Assert(false)
            } else {
                @Assert(true)
            }

            @Assert(resultList[4].getOrThrow(), testExistValue1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testMsetKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testMsetKey2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testMsetKey3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                client.del(testExistKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testIncr(): Unit {
        let client = redisClient.getOrThrow()
        let testIncrKey1 = "testIncrKey1"
        let testIncrValue1 = 10
        try {
            client.del(testIncrKey1)

            println("SET ${testIncrKey1} ${testIncrValue1}")
            var result = client.set(testIncrKey1, testIncrValue1.toString())
            println(result)

            println("INCR ${testIncrKey1}")
            let incrResult = client.incr(testIncrKey1)
            println(incrResult)
            @Assert(incrResult, testIncrValue1 + 1)

            println("SET ${testIncrKey1} abcde")
            result = client.set(testIncrKey1, "abcde")
            println(result)

            try {
                println("INCR ${testIncrKey1}")
                let incrResult = client.incr(testIncrKey1)
                println(incrResult)
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testIncrKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testIncrBy(): Unit {
        let client = redisClient.getOrThrow()
        let testIncrByKey1 = "testIncrByKey1"
        let testIncrByValue1 = 10
        let increment = 5
        try {
            client.del(testIncrByKey1)

            println("SET ${testIncrByKey1} ${testIncrByValue1}")
            var result = client.set(testIncrByKey1, (testIncrByValue1).toString())
            println(result)

            println("INCRBY ${testIncrByKey1} ${increment}")
            let incrResult = client.incrBy(testIncrByKey1, increment)
            println(incrResult)
            @Assert(incrResult, testIncrByValue1 + increment)

            println("SET ${testIncrByKey1} abcde")
            result = client.set(testIncrByKey1, "abcde")
            println(result)

            try {
                println("INCRBY ${testIncrByKey1} ${increment}")
                let incrResult = client.incrBy(testIncrByKey1, increment)
                println(incrResult)
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testIncrByKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testIncrFloat(): Unit {
        let client = redisClient.getOrThrow()
        let testIncrFloatKey1 = "testIncrFloatKey1"
        let testIncrFloatValue1 = 10.50
        let increment1 = 0.1

        let testIncrFloatKey2 = "testIncrFloatKey1"
        let testIncrFloatValue2 = "5.0e3"
        let increment2 = 2.0e2
        try {
            client.del(testIncrFloatKey1)

            println("SET ${testIncrFloatKey1} ${testIncrFloatValue1}")
            var result = client.set(testIncrFloatKey1, (testIncrFloatValue1).toString())
            println(result)

            println("INCRBY ${testIncrFloatKey1} ${increment1}")
            var incrResult = client.incrByFloat(testIncrFloatKey1, increment1)
            println(incrResult)
            @Assert(incrResult, testIncrFloatValue1 + increment1)

            println("SET ${testIncrFloatKey2} ${testIncrFloatValue2}")
            result = client.set(testIncrFloatKey2, testIncrFloatValue2)
            println(result)

            println("INCRBY ${testIncrFloatKey1} ${increment1}")
            incrResult = client.incrByFloat(testIncrFloatKey2, increment2)
            println(incrResult)
            @Assert(incrResult, Float64.parse(testIncrFloatValue2) + increment2)

            println("SET ${testIncrFloatKey1} abcde")
            result = client.set(testIncrFloatKey1, "abcde")
            println(result)

            try {
                println("INCRBY ${testIncrFloatKey1} ${increment1}")
                let incrResult = client.incrByFloat(testIncrFloatKey1, increment1)
                println(incrResult)
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testIncrFloatKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testDecr(): Unit {
        let client = redisClient.getOrThrow()
        let testDecrKey1 = "testDecrKey1"
        let testDecrValue1 = 10
        try {
            client.del(testDecrKey1)

            println("SET ${testDecrKey1} ${testDecrValue1}")
            var result = client.set(testDecrKey1, testDecrValue1.toString())
            println(result)

            println("DECR ${testDecrKey1}")
            let decrResult = client.decr(testDecrKey1)
            println(decrResult)
            @Assert(decrResult, testDecrValue1 - 1)

            println("SET ${testDecrKey1} abcde")
            result = client.set(testDecrKey1, "abcde")
            println(result)

            try {
                println("DECR ${testDecrKey1}")
                let decrResult = client.decr(testDecrKey1)
                println(decrResult)
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testDecrKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testDecrBy(): Unit {
        let client = redisClient.getOrThrow()
        let testDecrByKey1 = "testDecrByKey1"
        let testDecrByValue1 = 10
        let decrement = 5
        try {
            client.del(testDecrByKey1)

            println("SET ${testDecrByKey1} ${testDecrByValue1}")
            var result = client.set(testDecrByKey1, (testDecrByValue1).toString())
            println(result)

            println("DECRBY ${testDecrByKey1} ${decrement}")
            let incrResult = client.decrBy(testDecrByKey1, decrement)
            println(incrResult)
            @Assert(incrResult, testDecrByValue1 - decrement)

            println("SET ${testDecrByKey1} abcde")
            result = client.set(testDecrByKey1, "abcde")
            println(result)

            try {
                println("DECRBY ${testDecrByKey1} ${decrement}")
                let decrResult = client.decrBy(testDecrByKey1, decrement)
                println(decrResult)
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testDecrByKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testAppend(): Unit {
        let client = redisClient.getOrThrow()
        let testAppendKey1 = "testAppendKey1"
        let testAppendValue1 = "Hello "
        let append = "Redis"
        try {
            client.del(testAppendKey1)

            println("SET ${testAppendKey1} ${testAppendValue1}")
            let result = client.set(testAppendKey1, testAppendValue1)
            println(result)

            println("APPEND ${testAppendKey1} ${append}")
            let appendResult = client.append(testAppendKey1, append)
            println(result)

            println("GET ${testAppendKey1}")
            let getResult = client.get(testAppendKey1)
            println(getResult)

            @Assert(getResult, "${testAppendValue1}${append}")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testAppendKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testSubstr(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 SUBSTR
        let testSubstrKey1 = "testSubstrKey1"
        let testSubstrValue1 = "Hello, Redis in Action"
        let subStringValue = "Redis"
        try {
            client.del(testSubstrKey1)

            println("SET ${testSubstrKey1} ${testSubstrValue1}")
            let result = client.set(testSubstrKey1, testSubstrValue1)
            println(result)

            println("SUBSTR ${testSubstrKey1}  7 12")
            var substrResult = client.substr(testSubstrKey1, 7, 11)
            if (let Some(result) <- substrResult) {
                println(result)
                @Assert(result, subStringValue)
            } else {
                println("nil")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testSubstrKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testStrlen(): Unit {
        let client = redisClient.getOrThrow()
        // 测试 SUBSTR
        let testStrlenKey1 = "testStrlenKey1"
        let testStrlenValue1 = "Hello, Redis in Action"
        try {
            client.del(testStrlenKey1)
            println("SET ${testStrlenKey1} ${testStrlenValue1}")
            let result = client.set(testStrlenKey1, testStrlenValue1)
            println(result)

            println("STRLEN ${testStrlenKey1} ")
            var strlenResult = client.strlen(testStrlenKey1)
            println(strlenResult)
            @Assert(strlenResult, testStrlenValue1.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(testStrlenKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }
}
