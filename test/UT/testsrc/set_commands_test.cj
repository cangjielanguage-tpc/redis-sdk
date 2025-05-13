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
public class SetCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testSadd(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a")
            var res = client.sadd(key1, "a")
            println(res)
            @Assert(1,res)

            println("SADD ${key1} a")
            res = client.sadd(key1, "a")
            println(res)
            @Assert(0,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testScard(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"
        let key2 = "bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SCARD ${key1}")
            res = client.scard(key1)
            println(res)
            @Assert(2,res)

            println("SCARD ${key2}")
            res = client.scard(key2)
            println(res)
            @Assert(0,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSdiff(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSdiff}foo"
        let key2 = "{testSdiff}bar"
        let key3 = "{testSdiff}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("SADD ${key1} x a b c")
            var res = client.sadd(key1, "x", "a", "b", "c")
            println(res)

            println("SADD ${key2} c")
            res = client.sadd(key2, "c")
            println(res)

            println("SADD ${key3} a d")
            res = client.sadd(key3, "a", "d")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("x")
            expected.add("b")

            println("SDIFF ${key1} ${key2} ${key3}")
            var res1 = client.sdiff(key1, key2, key3)
            println(res1)
            @Assert(expected ,res1)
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
    public func testSdiffstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSdiffstore}foo"
        let key2 = "{testSdiffstore}bar"
        let key3 = "{testSdiffstore}car"
        let key4 = "{testSdiffstore}tar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
            TestUtils.deleteKey(client, key4)

            println("SADD ${key1} x a b c")
            var res = client.sadd(key1, "x", "a", "b", "c")
            println(res)

            println("SADD ${key2} c")
            client.sadd(key2, "c")
            println(res)

            println("SADD ${key3} a b")
            client.sadd(key3, "a", "d")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("x")
            expected.add("b")

            println("SDIFFSTORE ${key4} ${key1} ${key2} ${key3}")
            res = client.sdiffstore(key4, key1, key2, key3)
            println(res)
            @Assert(2,res)

            println("SMEMBERS ${key4}")
            var res1 = client.smembers(key4)
            println(res1)
            @Assert(expected ,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
            TestUtils.deleteKey(client, key4)
        }
    }

    @TestCase
    public func testSinter(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSinter}foo"
        let key2 = "{testSinter}bar"
        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} b c")
            res = client.sadd(key2, "b", "c")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("b")
            println("SINTER ${key1} ${key2}")
            var res1 = client.sinter(key1, key2)
            println(res1)
            @Assert(expected ,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSintercard(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSintercard}foo"
        let key2 = "{testSintercard}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} a b c")
            client.sadd(key2, "a", "b", "c")
            println(res)

            println("SINTERCARD 2 ${key1} ${key2}")
            res = client.sintercard(key1, key2)
            println(res)
            @Assert(2 ,res)

            println("SINTERCARD 2 ${key1} ${key2} LIMIT 1")
            res = client.sintercard(1, key1, key2)
            println(res)
            @Assert(1 ,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSinterstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSinterstore}foo"
        let key2 = "{testSinterstore}bar"
        let key3 = "{testSinterstore}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} b c")
            client.sadd(key2, "b", "c")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("b")

            println("SINTERSTORE ${key3} ${key1} ${key2}")
            res = client.sinterstore(key3, key1, key2)
            println(res)
            @Assert(1 ,res)

            println("SMEMBERS ${key3}")
            var res1 = client.smembers(key3)
            println(res1)
            @Assert(expected,res1)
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
    public func testSismember(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SISMEMBER ${key1} a")
            var res1 = client.sismember(key1, "a")
            println(res1)
            @Assert(res1)

            println("SISMEMBER ${key1} c")
            res1 = client.sismember(key1, "c")
            println(res1)
            @Assert(!res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSmembers(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("a")
            expected.add("b")
            println("SMEMBERS ${key1}")
            var res1 = client.smembers(key1)
            println(res1)
            @Assert(expected,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSmismember(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SISMEMBER ${key1} a c")
            var res1 = client.smismember(key1, "a", "c")
            println(res1)
            @Assert(ArrayList<Bool>([true,false]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSmove(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSmove}foo"
        let key2 = "{testSmove}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} c")
            res = client.sadd(key2, "c")
            println(res)

            println("SMOVE ${key1} ${key2} a")
            var res1 = client.smove(key1, key2, "a")
            println(res1)
            @Assert(res1)

            let expectedSrc: HashSet<String> = HashSet<String>()
            expectedSrc.add("b")

            let expectedDst: HashSet<String> = HashSet<String>()
            expectedDst.add("a")
            expectedDst.add("c")

            println("SMEMBERS ${key1}")
            var res2 = client.smembers(key1)
            println(res2)
            @Assert(expectedSrc,res2)

            println("SMEMBERS ${key2}")
            res2 = client.smembers(key2)
            println(res2)
            @Assert(expectedDst,res2)

            println("SMOVE ${key1} ${key2} a")
            res1 = client.smove(key1, key2, "a")
            println(res1)
            @Assert(!res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSpop(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"
        let key2 = "bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SPOP ${key1}")
            var value = client.spop(key1)
            println(value)
            @Assert(value == "a" || value == "b")

            println("SMEMBERS ${key1}")
            var res1 = client.smembers(key1)
            println(res1)
            @Assert(1, res1.size)

            println("SPOP ${key1}")
            value = client.spop(key1)
            println(value)

            println("SPOP ${key1}")
            value = client.spop(key1)
            println(value)
            @Assert(None,value)

            println("SPOP ${key2}")
            value = client.spop(key2)
            println(value)
            @Assert(None,value)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSpopWithCount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b c")
            var res = client.sadd(key1, "a", "b", "c")
            println(res)

            let expected: HashSet<String> = HashSet<String>()
            expected.add("a")
            expected.add("b")
            expected.add("c")

            println("SPOP ${key1} 2")
            var result = client.spop(key1, 2)
            println(result)
            @Assert(2,result.size)
            @Assert(result.subsetOf(expected))
            expected.remove(all: result)

            println("SPOP ${key1} 2")
            result = client.spop(key1, 2)
            println(result)
            @Assert(1,result.size)
            @Assert(result,expected)

            println("SPOP ${key1} 2")
            result = client.spop(key1, 2)
            println(result)
            @Assert(0,result.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSrandmember(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"
        let key2 = "bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SRANDMEMBER ${key1}")
            var value = client.srandmember(key1)
            println(value)
            @Assert(value == "a" || value == "b")

            println("SMEMBERS ${key1}")
            var res1 = client.smembers(key1)
            println(res1)
            @Assert(2, res1.size)

            println("SRANDMEMBER ${key1} 2")
            var result = client.srandmember(key1, 2)
            println(result)
            @Assert(2,result.size)
            @Assert(result[0] == "a" || result[0] == "b")

            println("SRANDMEMBER ${key2}")
            value = client.srandmember(key2)
            println(value)
            @Assert(None,value)

            println("SRANDMEMBER ${key2} 2")
            result = client.srandmember(key2, 2)
            println(result)
            @Assert(0,result.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSrem(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SREM ${key1} a")
            res = client.srem(key1, "a")
            println(res)
            @Assert(1,res)

            let expected = HashSet<String>();
            expected.add("b")

            println("SMEMBERS ${key1}")
            var res1 = client.smembers(key1)
            println(res1)
            @Assert(expected,res1)

            println("SREM ${key1} c")
            res = client.srem(key1, "c")
            println(res)
            @Assert(0,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSunion(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "{testSunion}foo"
        let key2 = "{testSunion}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} c b")
            res = client.sadd(key2, "c", "b")
            println(res)

            let expected = HashSet<String>();
            expected.add("a")
            expected.add("b")
            expected.add("c")

            println("SUNION ${key1} ${key2}")
            var res1 = client.sunion(key1, key2)
            println(res1)
            @Assert(expected,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testSunionstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testSunionstore}foo"
        let key2 = "{testSunionstore}bar"
        let key3 = "{testSunionstore}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SADD ${key2} c b")
            res = client.sadd(key2, "c", "b")
            println(res)

            let expected = HashSet<String>();
            expected.add("a")
            expected.add("b")
            expected.add("c")

            println("SUNIONSTORE ${key3} ${key1} ${key2}")
            res = client.sunionstore(key3, key1, key2)
            println(res)
            @Assert(3,res)

            println("SMEMBERS ${key3}")
            var res1 = client.smembers(key3)
            println(res1)
            @Assert(expected,res1)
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
    public func testSscan(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            println("SSCAN ${key1} 0")
            var (key, value) = client.sscan(key1, "0")
            println("(${key},${value})")
            @Assert("0",key)
            @Assert(value.size > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSscanMatch(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b aa")
            var res = client.sadd(key1, "a", "b", "aa")
            println(res)

            let scanParams = ScanParams().Match("a*")

            println("SSCAN ${key1} 0 MATCH a*")
            let (key, value) = client.sscan(key1, "0", scanParams)
            println("(${key},${value})")
            @Assert("0",key)
            @Assert(value.size > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testSscanCount(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("SADD ${key1} a b")
            var res = client.sadd(key1, "a", "b")
            println(res)

            let scanParams = ScanParams().count(2)
            println("SSCAN ${key1} 0 COUNT 2")
            let (key, value) = client.sscan(key1, "0", scanParams)
            println("(${key},${value})")
            @Assert(2,value.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }
}
