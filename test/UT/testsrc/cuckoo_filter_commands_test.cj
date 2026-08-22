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
public class CuckooFilterCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testCfreserve(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:reserve"
        try {
            TestUtils.deleteKey(client, key)

            println("CF.RESERVE ${key} 1000")
            var res = client.cfreserve(key, 1000)
            println(res)
            @Assert("OK", res)

            // 重复创建返回错误
            var dupError = false
            try {
                client.cfreserve(key, 1000)
            } catch (ex: RedisException) {
                println("expected error for duplicate reserve: ${ex.message}")
                dupError = true
            }
            @Assert(true, dupError)

            // 使用 BUCKETSIZE / MAXITERATIONS / EXPANSION 参数
            let keyParams = "cf:reserve:params"
            TestUtils.deleteKey(client, keyParams)
            res = client.cfreserve(
                keyParams,
                1000,
                CuckooFilterReserveParams().bucketsize(8).maxiterations(20).expansion(2)
            )
            println(res)
            @Assert("OK", res)

            // 验证参数生效
            var info = client.cfinfo(keyParams)
            @Assert(8, info.getBucketSize())
            @Assert(20, info.getMaxIterations())
            @Assert(2, info.getExpansionRate())
            TestUtils.deleteKey(client, keyParams)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
            TestUtils.deleteKey(client, "cf:reserve:params")
        }
    }

    @TestCase
    public func testCfadd(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:add"
        try {
            TestUtils.deleteKey(client, key)

            println("CF.ADD ${key} item1")
            var res = client.cfadd(key, "item1")
            println(res)
            @Assert(true, res)

            // CF.ADD 允许重复添加同一元素，仍然返回 true
            println("CF.ADD ${key} item1")
            res = client.cfadd(key, "item1")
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
    public func testCfaddnx(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:addnx"
        try {
            TestUtils.deleteKey(client, key)

            println("CF.ADDNX ${key} item1")
            var res = client.cfaddnx(key, "item1")
            println(res)
            @Assert(true, res)

            // CF.ADDNX 对同一元素返回 false
            println("CF.ADDNX ${key} item1")
            res = client.cfaddnx(key, "item1")
            println(res)
            @Assert(false, res)

            println("CF.ADDNX ${key} item2")
            res = client.cfaddnx(key, "item2")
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
    public func testCfcount(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:count"
        try {
            TestUtils.deleteKey(client, key)

            client.cfinsert(key, ["item1", "item2", "item2"])

            println("CF.COUNT ${key} item1")
            var res = client.cfcount(key, "item1")
            println(res)
            @Assert(1, res)

            println("CF.COUNT ${key} item2")
            res = client.cfcount(key, "item2")
            println(res)
            @Assert(2, res)

            // 未添加的元素返回 0
            println("CF.COUNT ${key} item3")
            res = client.cfcount(key, "item3")
            println(res)
            @Assert(0, res)

            // 不存在的 key 返回 0
            let notExistKey = "cf:count:notexist"
            TestUtils.deleteKey(client, notExistKey)
            res = client.cfcount(notExistKey, "item1")
            println(res)
            @Assert(0, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
            TestUtils.deleteKey(client, "cf:count:notexist")
        }
    }

    @TestCase
    public func testCfdel(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:del"
        try {
            TestUtils.deleteKey(client, key)

            client.cfinsert(key, ["item1", "item2", "item2"])

            println("CF.DEL ${key} item1")
            var res = client.cfdel(key, "item1")
            println(res)
            @Assert(true, res)

            // item1 已删除
            println("CF.DEL ${key} item1")
            res = client.cfdel(key, "item1")
            println(res)
            @Assert(false, res)

            // item2 添加了两次，第一次删除成功
            println("CF.DEL ${key} item2")
            res = client.cfdel(key, "item2")
            println(res)
            @Assert(true, res)

            // 第二次删除仍然成功（还剩一次）
            println("CF.DEL ${key} item2")
            res = client.cfdel(key, "item2")
            println(res)
            @Assert(true, res)

            // 第三次删除失败
            println("CF.DEL ${key} item2")
            res = client.cfdel(key, "item2")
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
    public func testCfexists(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:exists"
        try {
            TestUtils.deleteKey(client, key)

            client.cfadd(key, "item1")
            client.cfadd(key, "item2")

            println("CF.EXISTS ${key} item1")
            var res = client.cfexists(key, "item1")
            println(res)
            @Assert(true, res)

            println("CF.EXISTS ${key} item3")
            res = client.cfexists(key, "item3")
            println(res)
            @Assert(false, res)

            // 不存在的 key 返回 false
            let notExistKey = "cf:exists:notexist"
            TestUtils.deleteKey(client, notExistKey)
            res = client.cfexists(notExistKey, "item1")
            println(res)
            @Assert(false, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
            TestUtils.deleteKey(client, "cf:exists:notexist")
        }
    }

    @TestCase
    public func testCfmexists(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:mexists"
        try {
            TestUtils.deleteKey(client, key)

            client.cfinsert(key, ["item1", "item2"])

            println("CF.MEXISTS ${key} item1 item2 item3")
            var res = client.cfmexists(key, ["item1", "item2", "item3"])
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
    public func testCfinfo(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:info"
        try {
            TestUtils.deleteKey(client, key)

            client.cfreserve(key, 1000)
            client.cfadd(key, "item1")

            println("CF.INFO ${key}")
            var info = client.cfinfo(key)
            println(info)
            @Assert(1, info.getNumberItemsInserted())
            @Assert(1, info.getNumberFilters())
            @Assert(0, info.getNumberItemsDeleted())
            @Assert(2, info.getBucketSize())
            @Assert(1, info.getExpansionRate())
            @Assert(20, info.getMaxIterations())
            @Assert(true, info.getSize() > 0)
            @Assert(true, info.getNumberBuckets() > 0)

            // 删除一个元素后 Number of items deleted 变为 1
            client.cfdel(key, "item1")
            info = client.cfinfo(key)
            @Assert(1, info.getNumberItemsDeleted())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testCfinsert(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:insert"
        try {
            TestUtils.deleteKey(client, key)

            println("CF.INSERT ${key} ITEMS item1 item2 item2")
            var res = client.cfinsert(key, ["item1", "item2", "item2"])
            println(res)
            var expected = ArrayList<Int64>()
            expected.add(1)
            expected.add(1)
            expected.add(1)
            @Assert(expected, res)

            // 验证 count
            var count = client.cfcount(key, "item2")
            @Assert(2, count)

            // 使用 CAPACITY 参数创建新过滤器
            let keyCapacity = "cf:insert:capacity"
            TestUtils.deleteKey(client, keyCapacity)
            println("CF.INSERT ${keyCapacity} CAPACITY 1000 ITEMS item1")
            res = client.cfinsert(keyCapacity, ["item1"], CuckooFilterInsertParams().capacity(1000))
            println(res)
            expected = ArrayList<Int64>()
            expected.add(1)
            @Assert(expected, res)
            TestUtils.deleteKey(client, keyCapacity)

            // NOCREATE 测试: filter 不存在时应该返回错误
            let keyNoCreate = "cf:insert:nocreate"
            TestUtils.deleteKey(client, keyNoCreate)
            var noCreateError = false
            try {
                client.cfinsert(keyNoCreate, ["item1"], CuckooFilterInsertParams().nocreate())
            } catch (ex: RedisException) {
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
    public func testCfinsertnx(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:insertnx"
        try {
            TestUtils.deleteKey(client, key)

            println("CF.INSERTNX ${key} CAPACITY 1000 ITEMS item1 item2")
            var res = client.cfinsertnx(key, ["item1", "item2"], CuckooFilterInsertParams().capacity(1000))
            println(res)
            var expected = ArrayList<Int64>()
            expected.add(1)
            expected.add(1)
            @Assert(expected, res)

            // 已存在的元素返回 0，新元素返回 1
            println("CF.INSERTNX ${key} ITEMS item1 item2 item3")
            res = client.cfinsertnx(key, ["item1", "item2", "item3"])
            println(res)
            expected = ArrayList<Int64>()
            expected.add(0)
            expected.add(0)
            expected.add(1)
            @Assert(expected, res)

            // NOCREATE 测试: filter 不存在时应该返回错误
            let keyNoCreate = "cf:insertnx:nocreate"
            TestUtils.deleteKey(client, keyNoCreate)
            var noCreateError = false
            try {
                client.cfinsertnx(keyNoCreate, ["item1"], CuckooFilterInsertParams().nocreate())
            } catch (ex: RedisException) {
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
    public func testCfscandumpAndLoadchunk(): Unit {
        let client = redisClient.getOrThrow()

        let sourceKey = "cf:scandump:source"
        let destKey = "cf:scandump:dest"
        try {
            TestUtils.deleteKey(client, sourceKey)
            TestUtils.deleteKey(client, destKey)

            // 创建并填充源 Cuckoo filter
            client.cfreserve(sourceKey, 8)
            client.cfadd(sourceKey, "item1")
            client.cfadd(sourceKey, "item2")
            client.cfadd(sourceKey, "item3")

            // 使用 SCANDUMP 导出所有 chunk
            var chunks = ArrayList<(Int64, Array<Byte>)>()
            var iterator: Int64 = 0
            while (true) {
                println("CF.SCANDUMP ${sourceKey} ${iterator}")
                let (iter, dataOpt) = client.cfscandump(sourceKey, iterator)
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
                println("CF.LOADCHUNK ${destKey} ${iter} <data of ${data.size} bytes>")
                var res = client.cfloadchunk(destKey, iter, data)
                println(res)
                @Assert("OK", res)
            }

            // 验证恢复后的 filter 中存在的项
            var exists = client.cfexists(destKey, "item1")
            @Assert(true, exists)

            exists = client.cfexists(destKey, "item2")
            @Assert(true, exists)

            exists = client.cfexists(destKey, "item3")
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
    public func testCfinfoNotExistKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:info:notexist"
        try {
            TestUtils.deleteKey(client, key)

            // CF.INFO 作用于不存在的 key 应抛出 RedisException
            var errorCaught = false
            try {
                client.cfinfo(key)
            } catch (ex: RedisException) {
                println("expected error for CF.INFO on non-existent key: ${ex.message}")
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
    public func testCfscandumpNotExistKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:scandump:notexist"
        try {
            TestUtils.deleteKey(client, key)

            // CF.SCANDUMP 作用于不存在的 key 应抛出 RedisException
            var errorCaught = false
            try {
                client.cfscandump(key, 0)
            } catch (ex: RedisException) {
                println("expected error for CF.SCANDUMP on non-existent key: ${ex.message}")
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
    public func testCfaddWrongTypeKey(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:add:wrongtype"
        try {
            TestUtils.deleteKey(client, key)

            // 先创建一个普通的 String key
            client.set(key, "plain-string-value")

            // CF.ADD 作用于普通 String key 应抛出 WRONGTYPE 错误
            var errorCaught = false
            try {
                client.cfadd(key, "item1")
            } catch (ex: RedisException) {
                println("expected WRONGTYPE error for CF.ADD on string key: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // CF.DEL 作用于普通 String key 应抛出 WRONGTYPE 错误
            errorCaught = false
            try {
                client.cfdel(key, "item1")
            } catch (ex: RedisException) {
                println("expected WRONGTYPE error for CF.DEL on string key: ${ex.message}")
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
    public func testCfmexistsEmptyItems(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:mexists:empty"
        try {
            TestUtils.deleteKey(client, key)

            // CF.MEXISTS 传空数组应在 builder 层抛出 RedisException
            var errorCaught = false
            try {
                client.cfmexists(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for CF.MEXISTS with empty items: ${ex.message}")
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
    public func testCfinsertEmptyItems(): Unit {
        let client = redisClient.getOrThrow()

        let key = "cf:insert:empty"
        try {
            TestUtils.deleteKey(client, key)

            // CF.INSERT 传空数组应在 builder 层抛出 RedisException
            var errorCaught = false
            try {
                client.cfinsert(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for CF.INSERT with empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // 带参数的 CF.INSERT 传空数组也应抛出 RedisException
            errorCaught = false
            try {
                client.cfinsert(key, Array<String>(), CuckooFilterInsertParams().capacity(100))
            } catch (ex: RedisException) {
                println("expected error for CF.INSERT with params and empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // CF.INSERTNX 传空数组应在 builder 层抛出 RedisException
            errorCaught = false
            try {
                client.cfinsertnx(key, Array<String>())
            } catch (ex: RedisException) {
                println("expected error for CF.INSERTNX with empty items: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // 带参数的 CF.INSERTNX 传空数组也应抛出 RedisException
            errorCaught = false
            try {
                client.cfinsertnx(key, Array<String>(), CuckooFilterInsertParams().capacity(100))
            } catch (ex: RedisException) {
                println("expected error for CF.INSERTNX with params and empty items: ${ex.message}")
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
    public func testCuckooFilterInfoEquatable(): Unit {
        // 测试 CuckooFilterInfo 的 Equatable 实现
        let info1 = CuckooFilterInfo(1080, 512, 1, 1, 0, 2, 1, 20)
        let info2 = CuckooFilterInfo(1080, 512, 1, 1, 0, 2, 1, 20)
        let info3 = CuckooFilterInfo(1080, 512, 1, 1, 0, 2, 1, 30)

        @Assert(info1 == info2, true)
        @Assert(info1 != info3, true)
        @Assert(info1 == info3, false)
    }
}
