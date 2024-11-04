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

import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HyperLogLogCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testPfadd(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("PFADD ${key1} a")
            var res = client.pfadd(key1, "a")
            println(res)
            @Assert(true,res)

            println("PFADD ${key1} a")
            res = client.pfadd(key1, "a")
            println(res)
            @Assert(false,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testPfcount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "hll"

        try {
            TestUtils.deleteKey(client, key1)

            println("PFADD ${key1} a b c")
            var res = client.pfadd(key1, "a", "b", "c")
            println(res)
            @Assert(true,res)

            println("PFADD ${key1} c c c")
            res = client.pfadd(key1, "c", "c", "c")
            println(res)
            @Assert(false,res)

            println("PFADD ${key1} a b")
            res = client.pfadd(key1, "a", "b")
            println(res)
            @Assert(false,res)

            println("PFCOUNT ${key1}")
            var res1 = client.pfcount(key1)
            println(res1)
            @Assert(3,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testPfcounts(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testPfcounts}hll_1"
        let key2 = "{testPfcounts}hll_2"
        let key3 = "{testPfcounts}hll_3"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("PFADD ${key1} a b c")
            var res = client.pfadd(key1, "a", "b", "c")
            println(res)
            @Assert(true,res)

            println("PFADD ${key2} a b c")
            res = client.pfadd(key2, "a", "b", "c")
            println(res)
            @Assert(true,res)

            println("PFADD ${key3} a b cc")
            res = client.pfadd(key3, "a", "b", "cc")
            println(res)
            @Assert(true,res)

            println("PFCOUNT ${key1}")
            var res1 = client.pfcount(key1)
            println(res1)
            @Assert(3,res1)

            println("PFCOUNT ${key2}")
            res1 = client.pfcount(key2)
            println(res1)
            @Assert(3,res1)

            println("PFCOUNT ${key3}")
            res1 = client.pfcount(key3)
            println(res1)
            @Assert(3,res1)

            println("PFCOUNT ${key1} ${key2}")
            res1 = client.pfcount(key1, key2)
            println(res1)
            @Assert(3,res1)

            println("PFCOUNT ${key1} ${key2} ${key3}")
            res1 = client.pfcount(key1, key2, key3)
            println(res1)
            @Assert(4,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
        }
    }

    @TestCase
    public func testPfmerge(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testPfmerge}foo"
        let key2 = "{testPfmerge}bar"
        let key3 = "{testPfmerge}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("PFADD ${key1} foo bar zop a")
            var res = client.pfadd(key1, "foo", "bar", "zop", "a")
            println(res)
            @Assert(true,res)

            println("PFADD ${key2} a b c foo")
            res = client.pfadd(key2, "a", "b", "c", "foo")
            println(res)
            @Assert(true,res)

            println("PFMERGE ${key3} ${key2} ${key1}")
            var res1 = client.pfmerge(key3, key2, key1)
            println(res1)
            @Assert("OK",res1)

            println("PFCOUNT ${key3}")
            var res2 = client.pfcount(key3)
            println(res2)
            @Assert(6,res2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
        }
    }
}
