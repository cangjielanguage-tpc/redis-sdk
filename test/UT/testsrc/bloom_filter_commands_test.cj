/**
 * Copyright 2026 Beijing Baolande Software Corporation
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

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

@Test
public class BloomFilterCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testBfreserve(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:reserve"
        try {
            TestUtils.deleteKey(client, key)

            println("BF.RESERVE ${key} 0.01 1000")
            var res = client.bfreserve(key, 0.01, 1000)
            println(res)
            @Assert("OK", res)

            // 重复创建返回错误
            var dupError = false
            try {
                client.bfreserve(key, 0.01, 1000)
            } catch (ex: Exception) {
                println("expected error for duplicate reserve: ${ex.message}")
                dupError = true
            }
            @Assert(true, dupError)

            // 使用 EXPANSION 和 NONSCALING 参数
            let keyExp = "bf:reserve:exp"
            TestUtils.deleteKey(client, keyExp)
            res = client.bfreserve(keyExp, 0.01, 1000, BloomFilterReserveParams().expansion(2))
            @Assert("OK", res)

            let keyNon = "bf:reserve:non"
            TestUtils.deleteKey(client, keyNon)
            res = client.bfreserve(keyNon, 0.01, 1000, BloomFilterReserveParams().nonscaling())
            @Assert("OK", res)

            TestUtils.deleteKey(client, keyExp)
            TestUtils.deleteKey(client, keyNon)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
            TestUtils.deleteKey(client, "bf:reserve:exp")
            TestUtils.deleteKey(client, "bf:reserve:non")
        }
    }

    @TestCase
    public func testBfadd(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:add"
        try {
            TestUtils.deleteKey(client, key)

            println("BF.ADD ${key} item1")
            var res = client.bfadd(key, "item1")
            println(res)
            @Assert(true, res)

            println("BF.ADD ${key} item1")
            res = client.bfadd(key, "item1")
            println(res)
            @Assert(false, res)

            println("BF.ADD ${key} item2")
            res = client.bfadd(key, "item2")
            println(res)
            @Assert(true, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfexists(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:exists"
        try {
            TestUtils.deleteKey(client, key)

            client.bfadd(key, "item1")
            client.bfadd(key, "item2")

            println("BF.EXISTS ${key} item1")
            var res = client.bfexists(key, "item1")
            println(res)
            @Assert(true, res)

            println("BF.EXISTS ${key} item2")
            res = client.bfexists(key, "item2")
            println(res)
            @Assert(true, res)

            println("BF.EXISTS ${key} item3")
            res = client.bfexists(key, "item3")
            println(res)
            @Assert(false, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfmadd(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:madd"
        try {
            TestUtils.deleteKey(client, key)

            println("BF.MADD ${key} item1 item2 item2")
            var res = client.bfmadd(key, ["item1", "item2", "item2"])
            println(res)
            var expected = ArrayList<Bool>()
            expected.add(true)
            expected.add(true)
            expected.add(false)
            @Assert(expected, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfmexists(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:mexists"
        try {
            TestUtils.deleteKey(client, key)

            client.bfmadd(key, ["item1", "item2"])

            println("BF.MEXISTS ${key} item1 item2 item3")
            var res = client.bfmexists(key, ["item1", "item2", "item3"])
            println(res)
            var expected = ArrayList<Bool>()
            expected.add(true)
            expected.add(true)
            expected.add(false)
            @Assert(expected, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfcard(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:card"
        try {
            TestUtils.deleteKey(client, key)

            client.bfreserve(key, 0.01, 1000)
            client.bfadd(key, "item1")
            client.bfadd(key, "item2")
            client.bfadd(key, "item3")

            println("BF.CARD ${key}")
            var res = client.bfcard(key)
            println(res)
            @Assert(3, res)

            // 不存在的key返回0
            let notExistKey = "bf:card:notexist"
            TestUtils.deleteKey(client, notExistKey)
            res = client.bfcard(notExistKey)
            println(res)
            @Assert(0, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
            TestUtils.deleteKey(client, "bf:card:notexist")
        }
    }

    @TestCase
    public func testBfinfo(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:info"
        try {
            TestUtils.deleteKey(client, key)

            client.bfreserve(key, 0.01, 1000)
            client.bfadd(key, "item1")

            println("BF.INFO ${key}")
            var info = client.bfinfo(key)
            println(info)
            @Assert(1000, info.getCapacity())
            @Assert(1, info.getNumberItemsInserted())
            @Assert(1, info.getNumberFilters())
            @Assert(2, info.getExpansionRate())

            println("BF.INFO ${key} CAPACITY")
            var capacity = client.bfinfo(key, BloomFilterInfoSection.CAPACITY)
            println(capacity)
            @Assert(1000, capacity)

            println("BF.INFO ${key} ITEMS")
            var items = client.bfinfo(key, BloomFilterInfoSection.ITEMS)
            println(items)
            @Assert(1, items)

            println("BF.INFO ${key} FILTERS")
            var filters = client.bfinfo(key, BloomFilterInfoSection.FILTERS)
            println(filters)
            @Assert(1, filters)

            println("BF.INFO ${key} SIZE")
            var size = client.bfinfo(key, BloomFilterInfoSection.SIZE)
            println(size)
            @Assert(true, size > 0)

            println("BF.INFO ${key} EXPANSION")
            var expansion = client.bfinfo(key, BloomFilterInfoSection.EXPANSION)
            println(expansion)
            @Assert(2, expansion)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfinsert(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:insert"
        try {
            TestUtils.deleteKey(client, key)

            println("BF.INSERT ${key} ITEMS foo bar baz")
            var res = client.bfinsert(key, ["foo", "bar", "baz"])
            println(res)
            var expected = ArrayList<Bool>()
            expected.add(true)
            expected.add(true)
            expected.add(true)
            @Assert(expected, res)

            // 再次插入，foo 应该返回 false（可能已存在）
            println("BF.INSERT ${key} ITEMS foo bar")
            res = client.bfinsert(key, ["foo", "bar"])
            println(res)
            expected = ArrayList<Bool>()
            expected.add(false)
            expected.add(false)
            @Assert(expected, res)

            // 使用参数创建新的过滤器
            let keyParams = "bf:insert:params"
            TestUtils.deleteKey(client, keyParams)
            println("BF.INSERT ${keyParams} CAPACITY 10000 ERROR 0.001 ITEMS hello")
            res = client.bfinsert(
                keyParams,
                ["hello"],
                BloomFilterInsertParams().capacity(10000).error(0.001)
            )
            println(res)
            expected = ArrayList<Bool>()
            expected.add(true)
            @Assert(expected, res)

            // 验证 capacity
            var capacity = client.bfinfo(keyParams, BloomFilterInfoSection.CAPACITY)
            @Assert(10000, capacity)

            TestUtils.deleteKey(client, keyParams)

            // NOCREATE 测试: filter不存在时应该返回错误
            let keyNoCreate = "bf:insert:nocreate"
            TestUtils.deleteKey(client, keyNoCreate)
            var noCreateError = false
            try {
                client.bfinsert(
                    keyNoCreate,
                    ["foo"],
                    BloomFilterInsertParams().nocreate()
                )
            } catch (ex: Exception) {
                println("expected error for NOCREATE on non-existent filter: ${ex.message}")
                noCreateError = true
            }
            @Assert(true, noCreateError)
            TestUtils.deleteKey(client, keyNoCreate)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfscandumpAndLoadchunk(): Unit {
        let client = redisClient.getOrThrow()

        let sourceKey = "bf:scandump:source"
        let destKey = "bf:scandump:dest"
        try {
            TestUtils.deleteKey(client, sourceKey)
            TestUtils.deleteKey(client, destKey)

            // 创建并填充源 Bloom filter
            client.bfreserve(sourceKey, 0.1, 10)
            client.bfadd(sourceKey, "item1")
            client.bfadd(sourceKey, "item2")
            client.bfadd(sourceKey, "item3")

            // 使用 SCANDUMP 导出所有 chunk
            var chunks = ArrayList<(Int64, Array<Byte>)>()
            var iterator: Int64 = 0
            while (true) {
                println("BF.SCANDUMP ${sourceKey} ${iterator}")
                let (iter, dataOpt) = client.bfscandump(sourceKey, iterator)
                println("iterator=${iter}")
                if (iter == 0) {
                    break
                }
                if (let Some(data) <- dataOpt) {
                    chunks.add((iter, data))
                } else {
                    break
                }
                iterator = iter
            }
            println("scandump got ${chunks.size} chunks")
            @Assert(true, chunks.size > 0)

            // 使用 LOADCHUNK 恢复到目标 key
            for ((iter, data) in chunks) {
                println("BF.LOADCHUNK ${destKey} ${iter} <data of ${data.size} bytes>")
                var res = client.bfloadchunk(destKey, iter, data)
                println(res)
                @Assert("OK", res)
            }

            // 验证恢复后的 filter 中存在的项
            var exists = client.bfexists(destKey, "item1")
            @Assert(true, exists)

            exists = client.bfexists(destKey, "item2")
            @Assert(true, exists)

            exists = client.bfexists(destKey, "item3")
            @Assert(true, exists)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, sourceKey)
            TestUtils.deleteKey(client, destKey)
        }
    }

    @TestCase
    public func testBfinfoNotExistKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:info:notexist"
        try {
            TestUtils.deleteKey(client, key)

            // BF.INFO 作用于不存在的 key 应抛出 RedisException
            var errorCaught = false
            try {
                client.bfinfo(key)
            } catch (ex: RedisException) {
                println("expected error for BF.INFO on non-existent key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // BF.INFO key CAPACITY 作用于不存在的 key 也应抛出 RedisException
            errorCaught = false
            try {
                client.bfinfo(key, BloomFilterInfoSection.CAPACITY)
            } catch (ex: RedisException) {
                println("expected error for BF.INFO section on non-existent key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfscandumpNotExistKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:scandump:notexist"
        try {
            TestUtils.deleteKey(client, key)

            // BF.SCANDUMP 作用于不存在的 key 应抛出 RedisException
            var errorCaught = false
            try {
                client.bfscandump(key, 0)
            } catch (ex: RedisException) {
                println("expected error for BF.SCANDUMP on non-existent key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfaddWrongTypeKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:add:wrongtype"
        try {
            TestUtils.deleteKey(client, key)

            // 先创建一个普通的 String key
            client.set(key, "plain-string-value")

            // BF.ADD 作用于普通 String key 应抛出 WRONGTYPE 错误
            var errorCaught = false
            try {
                client.bfadd(key, "item1")
            } catch (ex: RedisException) {
                println("expected WRONGTYPE error for BF.ADD on string key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // BF.EXISTS 作用于普通 String key 返回 false（Redis 行为：对错误类型 key 的 EXISTS 返回 0）
            var existsRes = client.bfexists(key, "item1")
            println("BF.EXISTS on string key returns: ${existsRes}")
            @Assert(false, existsRes)

            // BF.CARD 作用于普通 String key 应抛出 WRONGTYPE 错误
            errorCaught = false
            try {
                client.bfcard(key)
            } catch (ex: RedisException) {
                println("expected WRONGTYPE error for BF.CARD on string key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfmaddEmptyItems(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:madd:empty"
        try {
            TestUtils.deleteKey(client, key)

            // BF.MADD 传空数组应在 builder 层抛出 RedisException
            var errorCaught = false
            try {
                client.bfmadd(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for BF.MADD with empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfmexistsEmptyItems(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:mexists:empty"
        try {
            TestUtils.deleteKey(client, key)

            // BF.MEXISTS 传空数组应在 builder 层抛出 RedisException
            var errorCaught = false
            try {
                client.bfmexists(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for BF.MEXISTS with empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBfinsertEmptyItems(): Unit {
        let client = redisClient.getOrThrow()

        let key = "bf:insert:empty"
        try {
            TestUtils.deleteKey(client, key)

            // BF.INSERT 传空数组应在 builder 层抛出 RedisException
            var errorCaught = false
            try {
                client.bfinsert(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for BF.INSERT with empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // 带参数的 BF.INSERT 传空数组也应抛出 RedisException
            errorCaught = false
            try {
                client.bfinsert(key, Array<String>(), BloomFilterInsertParams().capacity(100))
            } catch (ex: RedisException) {
                println("expected error for BF.INSERT with params and empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testBloomFilterInfoEquatable(): Unit {
        // 测试 BloomFilterInfo 的 Equatable 实现
        let info1 = BloomFilterInfo(1000, 1480, 1, 1, 2)
        let info2 = BloomFilterInfo(1000, 1480, 1, 1, 2)
        let info3 = BloomFilterInfo(1000, 1480, 1, 2, 2)

        @Assert(info1 == info2, true)
        @Assert(info1 != info3, true)
        @Assert(info1 == info3, false)
    }
}
