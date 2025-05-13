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
public class SortedSetCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testZadd(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)
            @Assert(1,res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)
            @Assert(1,res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)
            @Assert(1,res)

            println("ZADD ${key1} 2.0 a")
            res = client.zadd(key1, 2.0, "a")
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
    public func testZaddWithParams(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} XX 1 a")
            var res = client.zadd(key1, 1.0, "a", ZAddParams().xx())
            println(res)
            @Assert(0,res)

            println("ZADD ${key1} 1 a")
            res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 a")
            res = client.zadd(key1, 2.0, "a", ZAddParams().nx())
            println(res)
            @Assert(0,res)

            println("ZSCORE ${key1}  a")
            var res1 = client.zscore(key1, "a")
            println(res1)
            @Assert(1.0,res1)

            let scoreMembers = HashMap<String, Float64>()
            scoreMembers.add("a", 2.0)
            scoreMembers.add("b", 1.0)

            println("ZADD ${key1} CH 2 a 1 b")
            res = client.zadd(key1, scoreMembers, ZAddParams().ch())
            println(res)
            @Assert(2,res)

            println("ZADD ${key1} LT 3 a")
            res = client.zadd(key1, 3.0, "a", ZAddParams().lt())
            println(res)

            println("ZSCORE ${key1}  a")
            res1 = client.zscore(key1, "a")
            println(res1)
            @Assert(2.0,res1)

            println("ZADD ${key1} LT 1 a")
            res = client.zadd(key1, 1.0, "a", ZAddParams().lt())
            println(res)

            println("ZSCORE ${key1}  a")
            res1 = client.zscore(key1, "a")
            println(res1)
            @Assert(1.0,res1)

            println("ZADD ${key1} GT 0 b")
            res = client.zadd(key1, 0.0, "b", ZAddParams().gt())
            println(res)

            println("ZSCORE ${key1}  b")
            res1 = client.zscore(key1, "b")
            println(res1)
            @Assert(1.0,res1)

            println("ZADD ${key1} GT 2 b")
            res = client.zadd(key1, 2.0, "b", ZAddParams().gt())
            println(res)

            println("ZSCORE ${key1}  b")
            res1 = client.zscore(key1, "b")
            println(res1)
            @Assert(2.0,res1)

            println("ZADD ${key1} NX INCR 1 b")
            res1 = client.zaddIncr(key1, 1.0, "b", ZAddParams().nx())
            println(res1)
            @Assert(None,res1)

            println("ZSCORE ${key1}  b")
            res1 = client.zscore(key1, "b")
            println(res1)
            @Assert(2.0,res1)

            println("ZADD ${key1} NX INCR 1 b")
            res1 = client.zaddIncr(key1, 1.0, "b", ZAddParams().xx())
            println(res1)
            @Assert(3.0,res1)

            println("ZSCORE ${key1}  b")
            res1 = client.zscore(key1, "b")
            println(res1)
            @Assert(3.0,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZscore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZSCORE ${key1}  b")
            var res1 = client.zscore(key1, "b")
            println(res1)
            @Assert(10.0,res1)

            println("ZSCORE ${key1}  c")
            res1 = client.zscore(key1, "c")
            println(res1)
            @Assert(0.1,res1)

            println("ZSCORE ${key1}  s")
            res1 = client.zscore(key1, "s")
            println(res1)
            @Assert(None,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testBzmpopSimple(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} NX 1 a")
            var res = client.zadd(key1, 1.0, "a", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 10 b")
            res = client.zadd(key1, 10.0, "b", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 0.1 c")
            res = client.zadd(key1, 0.1, "c", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 2.0 a")
            res = client.zadd(key1, 2.0, "a", ZAddParams().nx())
            println(res)

            println("BZMPOP timeout 1 ${key1} MAX")
            var res1 = client.bzmpop(1, SortedSetOption.MAX, key1)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert("b",member)
                @Assert(10.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("BZMPOP timeout 1 ${key1} MIN COUNT 2")
            let res2 = client.bzmpop(1, SortedSetOption.MIN, 2, key1)
            if (let Some((key, values)) <- res2) {
                println(key)
                for ((member, score) in values) {
                    print("${member},${score}\t")
                }
                println()
                @Assert(2,values.size)
            } else {
                println("None")
                @Assert(false)
            }

            println("BZMPOP timeout 1 ${key1} MAX")
            res1 = client.bzmpop(1, SortedSetOption.MAX, key1)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testBzpopmax(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testBzpopmax}foo"
        let key2 = "{testBzpopmax}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("ZADD ${key1} NX 1 a")
            var res = client.zadd(key1, 1.0, "a", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 10 b")
            res = client.zadd(key1, 10.0, "b", ZAddParams().nx())
            println(res)

            println("ZADD ${key2} NX 0.1 c")
            res = client.zadd(key2, 0.1, "c", ZAddParams().nx())
            println(res)

            println("BZPOPMAX ${key1} ${key2} 1")
            var res1 = client.bzpopmax(0, key1, key2)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert(key1,key)
                @Assert("b",member)
                @Assert(10.0,score)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testBzpopmin(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testBzpopmin}foo"
        let key2 = "{testBzpopmin}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("ZADD ${key1} NX 1 a")
            var res = client.zadd(key1, 1.0, "a", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 10 b")
            res = client.zadd(key1, 10.0, "b", ZAddParams().nx())
            println(res)

            println("ZADD ${key2} NX 0.1 c")
            res = client.zadd(key2, 0.1, "c", ZAddParams().nx())
            println(res)

            println("BZPOPMIN ${key2} ${key1} 0")
            var res1 = client.bzpopmin(0, key2, key1)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert(key2,key)
                @Assert("c",member)
                @Assert(0.1,score)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testInfinity(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1}  ${Float64.Inf} pos")
            var res = client.zadd(key1, Float64.Inf, "pos")
            println(res)

            println("ZSCORE ${key1} pos")
            var score = client.zscore(key1, "pos")
            println(score)

            @Assert(Float64.Inf,score.getOrThrow())

            println("ZADD ${key1}  ${-Float64.Inf} neg")
            res = client.zadd(key1, -Float64.Inf, "neg")
            println(res)

            println("ZSCORE ${key1} neg")
            score = client.zscore(key1, "neg")
            println(score)
            @Assert(-Float64.Inf,score.getOrThrow())

            println("ZADD ${key1} 0.0 zero")
            res = client.zadd(key1, 0.0, "zero")
            println(res)

            println("ZRANGE ${key1} 0 1 WITHSCORES")
            let set = client.zrangeWithScores(key1, 0, -1)
            for ((member, score) in set) {
                print("${member},${score}\t")
            }

            @Assert(3,set.size)

            var (member, score1) = set.get(0).getOrThrow()
            @Assert(-Float64.Inf,score1)
            (member, score1) = set.get(1).getOrThrow()
            @Assert(0.0,score1)
            (member, score1) = set.get(2).getOrThrow()
            @Assert(Float64.Inf,score1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZcard(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZCARD ${key1}")
            res = client.zcard(key1)
            println(res)
            @Assert(3,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZcount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZCOUNT ${key1} 0.01 2.1")
            res = client.zcount(key1, 0.01, 2.1)
            println(res)
            @Assert(2,res)

            println("ZCOUNT ${key1} 0.01 10")
            res = client.zcount(key1, 0.01, 10.0)
            println(res)
            @Assert(3,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZdiff(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZdiff}foo"
        let key2 = "{testZdiff}bar"
        let key3 = "{testZdiff}list12"
        let key4 = "{testZdiff}list22"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 1 a")
            res = client.zadd(key2, 1.0, "a")
            println(res)

            println("ZDIFF 2 ${key3} ${key4}")
            var res1 = client.zdiff(key3, key4)
            println(res1)
            @Assert(ArrayList<String>(),res1)

            println("ZDIFF 2 ${key1} ${key2}")
            res1 = client.zdiff(key1, key2)
            println(res1)
            @Assert(ArrayList<String>(["b"]),res1)

            println("ZDIFF 2 ${key1} ${key2} WITHSCORES")
            var res2 = client.zdiffWithScores(key1, key2)
            for ((member, score) in res2) {
                print("${member},${score}\t")
                @Assert("b",member)
                @Assert(2.0,score)
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testZdiffstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZdiffstore}foo"
        let key2 = "{testZdiffstore}bar"
        let key3 = "{testZdiffstore}car"
        let key4 = "{testZdiffstore}list12"
        let key5 = "{testZdiffstore}list22"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 1 a")
            res = client.zadd(key2, 1.0, "a")
            println(res)

            println("ZDIFFSTORE ${key3} 2 ${key4} ${key5}")
            var res1 = client.zdiffstore(key3, key4, key5)
            println(res1)
            @Assert(0,res1)

            println("ZDIFFSTORE ${key3} 2 ${key1} ${key2}")
            res1 = client.zdiffstore(key3, key1, key2)
            println(res1)
            @Assert(1,res1)

            println("ZRANGE ${key3} 0 -1")
            var res2 = client.zrange(key3, 0, -1)
            println(res2)
            @Assert(ArrayList<String>(["b"]),res2)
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
    public func testZrange(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZRANGE ${key1} 0 1")
            var res1 = client.zrange(key1, 0, 1)
            println(res1)
            @Assert(ArrayList<String>(["c","a"]),res1)

            println("ZRANGE ${key1} 0 100")
            res1 = client.zrange(key1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["c","a","b"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangeParams(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 aa")
            var res = client.zadd(key1, 1.0, "aa")
            println(res)

            println("ZADD ${key1} 1 c")
            res = client.zadd(key1, 1.0, "c")
            println(res)

            println("ZADD ${key1} 1 bb")
            res = client.zadd(key1, 1.0, "bb")
            println(res)

            println("ZADD ${key1} 1 d")
            res = client.zadd(key1, 1.0, "d")
            println(res)

            println("ZRANGE ${key1} [c (aa BYLEX REV")
            var res1 = client.zrange(key1, ZRangeParams.zrangeByLexParams("[c", "(aa").rev())
            println(res1)
            @Assert(ArrayList<String>(["c","bb"]),res1)

            println("ZRANGE ${key1} 0 1 BYSCORE")
            res1 = client.zrange(key1, ZRangeParams.zrangeByScoreParams(0.0, 1.0))
            println(res1)
            @Assert(ArrayList<String>(["aa","bb","c","d"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangeWithScores(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZRANGE ${key1} 0 1 WITHSCORES")
            var res1 = client.zrangeWithScores(key1, 0, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
                match (member) {
                    case "c" => @Expect(0.1,score)
                    case "a" => @Expect(2.0,score)
                    case _ => @Expect(false)
                }
            }
            println()
            println("ZRANGE ${key1} 0 100 WITHSCORES")
            res1 = client.zrangeWithScores(key1, 0, 100)
            for ((member, score) in res1) {
                print("${member},${score}\t")
                match (member) {
                    case "c" => @Expect(0.1,score)
                    case "a" => @Expect(2.0,score)
                    case "b" => @Expect(10.0,score)
                    case _ => @Expect(false)
                }
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZincrby(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZINCRBY ${key1} 2 a")
            var res1 = client.zincrby(key1, 2.0, "a")
            println(res1)
            @Assert(3.0,res1)

            println("ZRANGE ${key1} 0 100")
            var res2 = client.zrange(key1, 0, 100)
            println(res2)
            @Assert(ArrayList<String>(["b","a"]),res2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZincrbyWithParams(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZINCRBY ${key1} 2 a XX INCR")
            var res1 = client.zincrby(key1, 2.0, "a", ZIncrByParams().xx())
            println(res1)
            @Assert(None,res1)

            println("ZADD ${key1} 2 a")
            var res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZINCRBY ${key1} 1 a NX INCR")
            res1 = client.zincrby(key1, 1.0, "a", ZIncrByParams().nx())
            println(res1)
            @Assert(None,res1)

            println("ZSCORE ${key1} a")
            var res3 = client.zscore(key1, "a")
            println(res3)
            @Assert(2.0,res3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZinter(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZinter}foo"
        let key2 = "{testZinter}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 2 a")
            res = client.zadd(key2, 2.0, "a")
            println(res)

            println("ZINTER 2 ${key1} ${key2} WEIGHTS 2 2.5 AGGREGATE SUM")
            var res1 = client.zinter(ZParams().weights(2.0, 2.5).aggregate(Aggregate.SUM), key1, key2)
            println(res1)
            @Assert(ArrayList<String>(["a"]),res1)

            println("ZINTER 2 ${key1} ${key2} WEIGHTS 2 2.5 AGGREGATE SUM WITHSCORES")
            var res2 = client.zinterWithScores(
                ZParams().weights(2.0, 2.5).aggregate(Aggregate.SUM),
                key1,
                key2
            )
            for ((member, score) in res2) {
                print("${member},${score}\t")
                @Expect("a",member)
                @Expect(7.0,score)
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testZintercard(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZintercard}foo"
        let key2 = "{testZintercard}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 2 a")
            res = client.zadd(key2, 2.0, "a")
            println(res)

            println("ZADD ${key2} 1 b")
            res = client.zadd(key2, 1.0, "b")
            println(res)

            println("ZINTERCARD 2 ${key1} ${key2}")
            res = client.zintercard(key1, key2)
            println(res)
            @Assert(2,res)

            println("ZINTERCARD 1 ${key1} ${key2}")
            res = client.zintercard(1, key1, key2)
            println(res)
            @Assert(1,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testZinterstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZinterstore}foo"
        let key2 = "{testZinterstore}bar"
        let key3 = "{testZinterstore}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 2 a")
            res = client.zadd(key2, 2.0, "a")
            println(res)

            println("ZINTERSTORE ${key3} 2 ${key1} ${key2}")
            res = client.zinterstore(key3, key1, key2)
            println(res)
            @Assert(1,res)

            println("ZRANGE ${key3} 0 100")
            var res1 = client.zrangeWithScores(key3, 0, 100)
            for ((member, score) in res1) {
                print("${member},${score}\t")
                @Expect("a",member)
                @Expect(3.0,score)
            }
            println()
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
    public func testZinterstoreParams(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZinterstoreParams}foo"
        let key2 = "{testZinterstoreParams}bar"
        let key3 = "{testZinterstoreParams}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 2 b")
            res = client.zadd(key1, 2.0, "b")
            println(res)

            println("ZADD ${key2} 2 a")
            res = client.zadd(key2, 2.0, "a")
            println(res)

            println("ZINTERSTORE ${key3} 2 ${key1} ${key2}")
            res = client.zinterstore(key3, key1, key2)
            println(res)
            @Assert(1,res)

            println("ZRANGE ${key3} 0 100")
            var res1 = client.zrangeWithScores(key3, 0, 100)
            for ((member, score) in res1) {
                print("${member},${score}\t")
                @Expect("a",member)
                @Expect(3.0,score)
            }
            println()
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
    public func testZlexcount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 1 b")
            res = client.zadd(key1, 1.0, "b")
            println(res)

            println("ZADD ${key1} 1 c")
            res = client.zadd(key1, 1.0, "c")
            println(res)

            println("ZADD ${key1} 1 aa")
            res = client.zadd(key1, 1.0, "aa")
            println(res)

            println("ZLEXCOUNT ${key1} [aa (c")
            res = client.zlexcount(key1, "[aa", "(c")
            println(res)
            @Assert(2,res)

            println("ZLEXCOUNT ${key1} - +")
            res = client.zlexcount(key1, "-", "+")
            println(res)
            @Assert(4,res)

            println("ZLEXCOUNT ${key1} - (c")
            res = client.zlexcount(key1, "-", "(c")
            println(res)
            @Assert(3,res)

            println("ZLEXCOUNT ${key1} [aa +")
            res = client.zlexcount(key1, "[aa", "+")
            println(res)
            @Assert(3,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZmpop(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} NX 1 a")
            var res = client.zadd(key1, 1.0, "a", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 10 b")
            res = client.zadd(key1, 10.0, "b", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 0.1 c")
            res = client.zadd(key1, 0.1, "c", ZAddParams().nx())
            println(res)

            println("ZADD ${key1} NX 2.0 a")
            res = client.zadd(key1, 2.0, "a", ZAddParams().nx())
            println(res)

            println("ZMPOP timeout 1 ${key1} MAX")
            var res1 = client.zmpop(SortedSetOption.MAX, key1)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert("b",member)
                @Assert(10.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZMPOP timeout 1 ${key1} MIN COUNT 2")
            let res2 = client.zmpop(SortedSetOption.MIN, 2, key1)
            if (let Some((key, values)) <- res2) {
                println(key)
                for ((member, score) in values) {
                    print("${member},${score}\t")
                }
                println()
                @Assert(2,values.size)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZMPOP timeout 1 ${key1} MAX")
            res1 = client.zmpop(SortedSetOption.MAX, key1)
            if (let Some((key, (member, score))) <- res1) {
                println("(${key},(${member},${score}))")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZmscore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 a")
            res = client.zadd(key1, 2.0, "a")
            println(res)

            println("ZMSCORE ${key1} b c s")
            var res1 = client.zmscore(key1, "b", "c", "s")
            println(res1)
            @Assert(10.0,res1[0])
            @Assert(0.1,res1[1])
            @Assert(None,res1[2])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZpopmax(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZPOPMAX ${key1}")
            var res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert(false)
            } else {
                println("None")
            }

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 a")
            res = client.zadd(key1, 2.0, "d")
            println(res)

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("b",member)
                @Assert(10.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("d",member)
                @Assert(2.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("a",member)
                @Assert(1.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("c",member)
                @Assert(0.1,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZpopmaxWithCount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZPOPMAX ${key1} 2")
            var res1 = client.zpopmax(key1, 2)
            @Assert(0,res1.size)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 d")
            res = client.zadd(key1, 2.0, "d")
            println(res)

            println("ZADD ${key1} 0.03 e")
            res = client.zadd(key1, 0.03, "e")
            println(res)

            println("ZPOPMAX ${key1} 2")
            res1 = client.zpopmax(key1, 2)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)
            var (member, score) = res1[0]
            @Assert("b",member)
            @Assert(10.0,score)
            (member, score) = res1[1]
            @Assert("d",member)
            @Assert(2.0,score)

            println("ZPOPMAX ${key1} 3")
            res1 = client.zpopmax(key1, 3)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(3,res1.size)
            (member, score) = res1[0]
            @Assert("a",member)
            @Assert(1.0,score)
            (member, score) = res1[1]
            @Assert("c",member)
            @Assert(0.1,score)
            (member, score) = res1[2]
            @Assert("e",member)
            @Assert(0.03,score)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZpopmin(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZPOPMIN ${key1}")
            var res1 = client.zpopmin(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert(false)
            } else {
                println("None")
            }

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 d")
            res = client.zadd(key1, 2.0, "d")
            println(res)

            println("ZPOPMIN ${key1}")
            res1 = client.zpopmin(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("c",member)
                @Assert(0.1,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMIN ${key1}")
            res1 = client.zpopmin(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("a",member)
                @Assert(1.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMIN ${key1}")
            res1 = client.zpopmin(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("d",member)
                @Assert(2.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert("b",member)
                @Assert(10.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZPOPMAX ${key1}")
            res1 = client.zpopmax(key1)
            if (let Some((member, score)) <- res1) {
                println("${member},${score}")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZpopminWithCount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZPOPMIN ${key1} 2")
            var res1 = client.zpopmin(key1, 2)
            @Assert(0,res1.size)

            println("ZADD ${key1} 1 a")
            var res = client.zadd(key1, 1.0, "a")
            println(res)

            println("ZADD ${key1} 10 b")
            res = client.zadd(key1, 10.0, "b")
            println(res)

            println("ZADD ${key1} 0.1 c")
            res = client.zadd(key1, 0.1, "c")
            println(res)

            println("ZADD ${key1} 2.0 d")
            res = client.zadd(key1, 2.0, "d")
            println(res)

            println("ZADD ${key1} 0.03 e")
            res = client.zadd(key1, 0.03, "e")
            println(res)

            println("ZPOPMIN ${key1} 2")
            res1 = client.zpopmin(key1, 2)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)
            var (member, score) = res1[0]
            @Assert("e",member)
            @Assert(0.03,score)
            (member, score) = res1[1]
            @Assert("c",member)
            @Assert(0.1,score)

            println("ZPOPMIN ${key1} 3")
            res1 = client.zpopmin(key1, 3)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(3,res1.size)
            (member, score) = res1[0]
            @Assert("a",member)
            @Assert(1.0,score)
            (member, score) = res1[1]
            @Assert("d",member)
            @Assert(2.0,score)
            (member, score) = res1[2]
            @Assert("b",member)
            @Assert(10.0,score)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrandmember(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "list1"

        try {
            TestUtils.deleteKey(client, key1)

            println("ZRANDMEMBER ${key1}")
            var res = client.zrandmember(key1)
            println(res)
            @Assert(None,res)

            println("ZRANDMEMBER ${key1} 2")
            var res1 = client.zrandmember(key1, 2)
            println(res1)
            @Assert(0,res1.size)

            println("ZRANDMEMBER ${key1} 2 WITHSCORES")
            var res2 = client.zrandmemberWithScores(key1, 2)
            if (res2.size != 0) {
                for ((member, score) in res2) {
                    print("${member},${score}\t")
                }
                println()
            }
            @Assert(0,res2.size)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)

            println("ZADD ${key1} a 1 b 10 c 0.1")
            var res3 = client.zadd(key1, map)
            println(res3)

            println("ZRANDMEMBER ${key1}")
            res = client.zrandmember(key1)
            println(res)
            if (let Some(res) <- res) {
                @Assert(map.contains(res))
            } else {
                @Assert(false)
            }

            println("ZRANDMEMBER ${key1} 2")
            res1 = client.zrandmember(key1, 2)
            println(res1)
            @Assert(map.contains(all: res1))

            println("ZRANDMEMBER ${key1} 2 WITHSCORES")
            res2 = client.zrandmemberWithScores(key1, 2)
            for ((member, score) in res2) {
                print("${member},${score}\t")
                @Expect(map.get(member),score)
            }
            println()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangeByLex(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("aa", 1.0)
            map.add("c", 1.0)
            map.add("bb", 1.0)
            map.add("d", 1.0)

            println("ZADD ${key1} aa 1 c 1 bb 1 d 1")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANGEBYLEX ${key1} (aa [c")
            var res1 = client.zrangeByLex(key1, "(aa", "[c")
            println(res1)
            @Assert(ArrayList<String>(["bb","c"]),res1)

            println("ZRANGEBYLEX ${key1} - + LIMIT 1 2")
            res1 = client.zrangeByLex(key1, "-", "+", 1, 2)
            println(res1)
            @Assert(ArrayList<String>(["bb","c"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangebyscore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} a 1 b 10 c 0.1 a 2")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANGEBYSCORE ${key1} 0 2")
            var res1 = client.zrangeByScore(key1, 0.0, 2.0)
            println(res1)
            @Assert(ArrayList<String>(["c","a"]),res1)

            println("ZRANGEBYSCORE ${key1} 0 2 LIMIT 0 1")
            res1 = client.zrangeByScore(key1, 0.0, 2.0, 0, 1)
            println(res1)
            @Assert(ArrayList<String>(["c"]),res1)

            println("ZRANGEBYSCORE ${key1} 0 2 LIMIT 1 1")
            res1 = client.zrangeByScore(key1, 0.0, 2.0, 1, 1)
            println(res1)
            @Assert(ArrayList<String>(["a"]),res1)

            println("ZRANGEBYSCORE ${key1} -inf (2")
            res1 = client.zrangeByScore(key1, "-inf", "(2")
            println(res1)
            @Assert(ArrayList<String>(["c"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangebyscoreWithScores(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} a 1 b 10 c 0.1 a 2")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANGEBYSCORE ${key1} 0 2 WITHSCORES")
            var res1 = client.zrangeByScoreWithScores(key1, 0.0, 2.0)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)
            var (member, score) = res1.get(0).getOrThrow()
            @Assert("c",member)
            @Assert(0.1,score)
            (member, score) = res1.get(1).getOrThrow()
            @Assert("a",member)
            @Assert(2.0,score)

            println("ZRANGEBYSCORE ${key1} 0 2 WITHSCORES LIMIT 0 1")
            res1 = client.zrangeByScoreWithScores(key1, 0.0, 2.0, 0, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)
            (member, score) = res1.get(0).getOrThrow()
            @Assert("c",member)
            @Assert(0.1,score)

            println("ZRANGEBYSCORE ${key1} 0 2 WITHSCORES LIMIT 1 1")
            res1 = client.zrangeByScoreWithScores(key1, 0.0, 2.0, 1, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)
            (member, score) = res1.get(0).getOrThrow()
            @Assert("a",member)
            @Assert(2.0,score)

            println("ZRANGEBYSCORE ${key1} -inf (2 WITHSCORES")
            res1 = client.zrangeByScoreWithScores(key1, "-inf", "(2")
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)
            (member, score) = res1.get(0).getOrThrow()
            @Assert("c",member)
            @Assert(0.1,score)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrangestore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZrangestore}foo"
        let key2 = "{testZrangestore}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, Float64>()
            map.add("aa", 1.0)
            map.add("c", 2.0)
            map.add("bb", 3.0)

            println("ZADD ${key1} aa 1 c 2 bb 3")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANGESTORE ${key2} ${key1} 1 2")
            res = client.zrangestore(key2, key1, ZRangeParams(1, 2))
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key2} 0 -1")
            var res1 = client.zrange(key2, 0, -1)
            println(res1)
            @Assert(ArrayList<String>(["aa","c"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testZrank(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANK ${key1} a")
            res = client.zrank(key1, "a")
            println(res)
            @Assert(0,res)

            println("ZRANK ${key1} b")
            res = client.zrank(key1, "b")
            println(res)
            @Assert(1,res)

            println("ZRANK ${key1} d")
            res = client.zrank(key1, "d")
            println(res)
            @Assert(None,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrankWithScores(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZRANK ${key1} a WITHSCORE")
            var res1 = client.zrankWithScore(key1, "a")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(0,index)
                @Assert(1.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZRANK ${key1} b WITHSCORE")
            res1 = client.zrankWithScore(key1, "b")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(1,index)
                @Assert(2.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZRANK ${key1} d WITHSCORE")
            res1 = client.zrankWithScore(key1, "d")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrem(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREM ${key1} a")
            res = client.zrem(key1, "a")
            println(res)
            @Assert(1,res)

            println("ZRANGE ${key1} 0 100")
            var res1 = client.zrange(key1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["b"]),res1)

            println("ZREM ${key1} c")
            res = client.zrem(key1, "c")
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
    public func testZremrangebylex(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 1.0)
            map.add("c", 1.0)
            map.add("aa", 1.0)

            println("ZADD ${key1} 1 a 1 b 1 c 1 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREMRANGEBYLEX ${key1} [aa (c")
            res = client.zremrangeByLex(key1, "[aa", "(c")
            println(res)
            @Assert(2,res)

            println("ZRANGEBYLEX ${key1} - +")
            var res1 = client.zrangeByLex(key1, "-", "+")
            println(res1)
            @Assert(ArrayList<String>(["a","c"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZremrangebyrank(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} 1 a 10 b 0.1 c 2 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREMRANGEBYRANK ${key1} 0 0")
            res = client.zremrangeByRank(key1, 0, 0)
            println(res)
            @Assert(1,res)

            println("ZRANGE ${key1} 0 100")
            var res1 = client.zrange(key1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["a","b"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZremrangeByScore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} 1 a 10 b 0.1 c 2 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREMRANGEBYSCORE ${key1} 0 2")
            res = client.zremrangeByScore(key1, 0.0, 2.0)
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key1} 0 100")
            var res1 = client.zrange(key1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["b"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZremrangeByScoreExclusive(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} 1 a 10 b 0.1 c 2 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREMRANGEBYSCORE ${key1} (0 (2")
            res = client.zremrangeByScore(key1, "(0", "(2")
            println(res)
            @Assert(1,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrange(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} 1 a 10 b 0.1 c 2 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANGE ${key1} 0 1")
            var res1 = client.zrevrange(key1, 0, 1)
            println(res1)
            @Assert(ArrayList<String>(["b","a"]),res1)

            println("ZREVRANGE ${key1} 0 100")
            res1 = client.zrevrange(key1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["b","a","c"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrangeWithScores(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 10.0)
            map.add("c", 0.1)
            map.add("a", 2.0)

            println("ZADD ${key1} 1 a 10 b 0.1 c 2 aa")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANGE ${key1} 0 1")
            var res1 = client.zrevrangeWithScores(key1, 0, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)
            var (member, score) = res1.get(0).getOrThrow()
            @Assert("b",member)
            @Assert(10.0,score)
            (member, score) = res1.get(1).getOrThrow()
            @Assert("a",member)
            @Assert(2.0,score)

            println("ZREVRANGE ${key1} 0 100")
            res1 = client.zrevrangeWithScores(key1, 0, 100)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(3,res1.size)
            (member, score) = res1.get(0).getOrThrow()
            @Assert("b",member)
            @Assert(10.0,score)
            (member, score) = res1.get(1).getOrThrow()
            @Assert("a",member)
            @Assert(2.0,score)
            (member, score) = res1.get(2).getOrThrow()
            @Assert("c",member)
            @Assert(0.1,score)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrangeByLex(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("aa", 1.0)
            map.add("c", 1.0)
            map.add("bb", 1.0)
            map.add("d", 1.0)

            println("ZADD ${key1} 1 aa 1 c 1 bb 1 dd")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANGEBYLEX ${key1} [c (aa")
            var res1 = client.zrevrangeByLex(key1, "[c", "(aa")
            println(res1)
            @Assert(ArrayList<String>(["c","bb"]),res1)

            println("ZREVRANGEBYLEX ${key1} [c (aa")
            res1 = client.zrevrangeByLex(key1, "+", "-", 1, 2)
            println(res1)
            @Assert(ArrayList<String>(["c","bb"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrangebyscore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("1", 1.0)
            map.add("b", 2.0)
            map.add("c", 3.0)
            map.add("d", 4.0)
            map.add("e", 5.0)

            println("ZADD ${key1} 1 a 2 b 3 c 4 d 5 e")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANGEBYSCORE ${key1} 3 -1.0 LIMIT 0 1")
            var res1 = client.zrevrangeByScore(key1, 3.0, -1.0 / 0.0, 0, 1)
            println(res1)
            @Assert(ArrayList<String>(["c"]),res1)

            println("ZREVRANGEBYSCORE ${key1} 3.5 -1.0 LIMIT 0 2")
            res1 = client.zrevrangeByScore(key1, 3.5, -1.0 / 0.0, 0, 2)
            println(res1)
            @Assert(ArrayList<String>(["c","b"]),res1)

            println("ZREVRANGEBYSCORE ${key1} 3.5 -1.0 LIMIT 1 1")
            res1 = client.zrevrangeByScore(key1, 3.5, -1.0 / 0.0, 1, 1)
            println(res1)
            @Assert(ArrayList<String>(["b"]),res1)

            println("ZREVRANGEBYSCORE ${key1} 4 2")
            res1 = client.zrevrangeByScore(key1, 4.0, 2.0)
            println(res1)
            @Assert(ArrayList<String>(["d","c","b"]),res1)

            println("ZREVRANGEBYSCORE ${key1} 4 2 LIMIT 0 2")
            res1 = client.zrevrangeByScore(key1, "4", "2", 0, 2)
            println(res1)
            @Assert(ArrayList<String>(["d","c"]),res1)

            println("ZREVRANGEBYSCORE ${key1} +inf (4")
            res1 = client.zrevrangeByScore(key1, "+inf", "(4")
            println(res1)
            @Assert(ArrayList<String>(["e"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrangebyscoreWithScores(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("1", 1.0)
            map.add("b", 2.0)
            map.add("c", 3.0)
            map.add("d", 4.0)
            map.add("e", 5.0)

            println("ZADD ${key1} 1 a 2 b 3 c 4 d 5 e")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANGEBYSCORE ${key1} 3 -1.0 LIMIT 0 1 WITHSCORES")
            var res1 = client.zrevrangeByScoreWithScores(key1, 3.0, -1.0 / 0.0, 0, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)

            println("ZREVRANGEBYSCORE ${key1} 3.5 -1.0 LIMIT 0 2 WITHSCORES")
            res1 = client.zrevrangeByScoreWithScores(key1, 3.5, -1.0 / 0.0, 0, 2)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)

            println("ZREVRANGEBYSCORE ${key1} 3.5 -1.0 LIMIT 1 1 WITHSCORES")
            res1 = client.zrevrangeByScoreWithScores(key1, 3.5, -1.0 / 0.0, 1, 1)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)

            println("ZREVRANGEBYSCORE ${key1} 4 2 WITHSCORES")
            res1 = client.zrevrangeByScoreWithScores(key1, 4.0, 2.0)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(3,res1.size)

            println("ZREVRANGEBYSCORE ${key1} 4 2 LIMIT 0 2 WITHSCORES")
            res1 = client.zrevrangeByScoreWithScores(key1, "4", "2", 0, 2)
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res1.size)

            println("ZREVRANGEBYSCORE ${key1} +inf (4 WITHSCORES")
            res1 = client.zrevrangeByScoreWithScores(key1, "+inf", "(4")
            for ((member, score) in res1) {
                print("${member},${score}\t")
            }
            println()
            @Assert(1,res1.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZrevrank(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZREVRANK ${key1} a")
            res = client.zrevrank(key1, "a")
            println(res)
            @Assert(1,res)

            println("ZREVRANK ${key1} b")
            res = client.zrevrank(key1, "b")
            println(res)
            @Assert(0,res)

            println("ZREVRANK ${key1} c")
            res = client.zrevrank(key1, "c")
            println(res)
            @Assert(None,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    public func testZrevrankWithScore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("1", 1.0)
            map.add("b", 2.0)

            println("ZREVRANK ${key1} a WITHSCORE")
            var res1 = client.zrevrankWithScore(key1, "a")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(1,index)
                @Assert(1.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZREVRANK ${key1} b WITHSCORE")
            res1 = client.zrevrankWithScore(key1, "b")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(0,index)
                @Assert(2.0,score)
            } else {
                println("None")
                @Assert(false)
            }

            println("ZREVRANK ${key1} c WITHSCORE")
            res1 = client.zrevrankWithScore(key1, "c")
            if (let Some((index, score)) <- res1) {
                println("${index},${score}")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZscan(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)
            map.add("aa", 3.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZSCAN ${key1} 0")
            var (cursor, list) = client.zscan(key1, "0")
            println("${cursor}:")
            for ((member, score) in list) {
                print("${member},${score}\t")
            }
            println()
            @Assert("0",cursor)
            @Assert(list.size > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZscanMatch(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)
            map.add("aa", 3.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZSCAN ${key1} 0 MATCH a *")
            var (cursor, list) = client.zscan(key1, "0", ScanParams().Match("a*"))
            println("${cursor}:")
            for ((member, score) in list) {
                print("${member},${score}\t")
            }
            println()
            @Assert("0",cursor)
            @Assert(list.size, 2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZscanCount(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)
            map.add("aa", 3.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            println("ZSCAN ${key1} 0 COUNT 2")
            var (cursor, list) = client.zscan(key1, "0", ScanParams().count(3))
            println("${cursor}:")
            for ((member, score) in list) {
                print("${member},${score}\t")
            }
            println()
            @Assert("0",cursor)
            @Assert(list.size, 3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testZunion(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZunion}foo"
        let key2 = "{testZunion}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            map.add("a", 2.0)
            map.add("b", 2.0)
            println("ZADD ${key2} 2 a 2 b")
            res = client.zadd(key2, map)
            println(res)

            println("ZUNION ${key1} ${key2} WEIGHTS 2.0 2.5 AGGREGATE SUM")
            var res1 = client.zunion(ZParams().weights(2.0, 2.5).aggregate(Aggregate.SUM), key1, key2)
            println(res1)
            @Assert(ArrayList<String>(["a","b"]),res1)

            println("ZUNION ${key1} ${key2}")
            var res2 = client.zunionWithScores(
                ZParams().weights(2.0, 2.5).aggregate(Aggregate.SUM),
                key1,
                key2
            )
            for ((member, score) in res2) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res2.size)
            var (member, score) = res2.get(0).getOrThrow()
            @Assert("a",member)
            @Assert(7.0,score)

            (member, score) = res2.get(1).getOrThrow()
            @Assert("b",member)
            @Assert(9.0,score)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testZunionstore(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZunionstore}foo"
        let key2 = "{testZunionstore}bar"
        let key3 = "{testZunionstore}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            map.add("a", 2.0)
            map.add("b", 2.0)
            println("ZADD ${key2} 2 a 2 b")
            res = client.zadd(key2, map)
            println(res)

            println("ZUNION ${key1} ${key2}")
            res = client.zunionstore(key3, key1, key2)
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key3} 0 100 WITHSCORES")
            var res2 = client.zrangeWithScores(key3, 0, 100)
            for ((member, score) in res2) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res2.size)
            var (member, score) = res2.get(0).getOrThrow()
            @Assert("a",member)
            @Assert(3.0,score)

            (member, score) = res2.get(1).getOrThrow()
            @Assert("b",member)
            @Assert(4.0,score)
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
    public func testZunionstoreParams(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testZunionstoreParams}foo"
        let key2 = "{testZunionstoreParams}bar"
        let key3 = "{testZunionstoreParams}car"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)

            let map = HashMap<String, Float64>()
            map.add("a", 1.0)
            map.add("b", 2.0)

            println("ZADD ${key1} 1 a 2 b")
            var res = client.zadd(key1, map)
            println(res)

            map.add("a", 2.0)
            map.add("b", 2.0)
            println("ZADD ${key2} 2 a 2 b")
            res = client.zadd(key2, map)
            println(res)

            println("ZUNION ${key1} ${key2}")
            res = client.zunionstore(key3, ZParams().weights(2.0, 2.5).aggregate(Aggregate.SUM), key1, key2)
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key3} 0 100 WITHSCORES")
            var res2 = client.zrangeWithScores(key3, 0, 100)
            for ((member, score) in res2) {
                print("${member},${score}\t")
            }
            println()
            @Assert(2,res2.size)
            var (member, score) = res2.get(0).getOrThrow()
            @Assert("a",member)
            @Assert(7.0,score)

            (member, score) = res2.get(1).getOrThrow()
            @Assert("b",member)
            @Assert(9.0,score)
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
