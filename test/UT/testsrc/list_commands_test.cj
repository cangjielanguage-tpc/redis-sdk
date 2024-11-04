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
public class ListCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testBlmove(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "{testBlmove}foo"
        let v1 = "v1"
        let v2 = "v2"
        let v3 = "v3"

        let key2 = "{testBlmove}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            spawn {
                sleep(100 * Duration.millisecond)

                let client = TestUtils.buildUnifiedRedisClient()

                println("RPUSH ${key1} ${v1} ${v2} ${v3}")
                var res = client.rpush(key1, v1, v2, v3)
                println(res)
            }

            println("BLMOVE ${key1} ${key2} RIGHT LEFT 1000")
            var res1 = client.blmove(key1, key2, ListDirection.RIGHT, ListDirection.LEFT, 1000.0)
            println(res1)
            @Assert(v3,res1)

            println("LRANGE ${key1} 0 -1")
            var res2 = client.lrange(key1, 0, -1)
            println(res2)
            @Assert(res2,ArrayList<String>([v1,v2]))

            println("LRANGE ${key2} 0 -1")
            res2 = client.lrange(key2, 0, -1)
            println(res2)
            @Assert(res2,ArrayList<String>([v3]))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testBlmpopSimple(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBlmpopSimple}list1"
        let list2 = "{testBlmpopSimple}list2"
        let v1 = "one"
        let v2 = "two"
        let v3 = "three"
        let v4 = "four"
        let v5 = "five"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("LPUSH ${list1} ${v1} ${v2} ${v3} ${v4} ${v5}")
            var res = client.lpush(list1, v1, v2, v3, v4, v5)
            println(res)

            println("LPUSH ${list2} ${v1} ${v2} ${v3} ${v4} ${v5}")
            res = client.lpush(list2, v1, v2, v3, v4, v5)
            println(res)

            println("BLMPOP 1000 2 ${list1} ${list2} LEFT")
            var response = client.blmpop(1.0, ListDirection.LEFT, list1, list2)
            var (key, value) = response.getOrThrow()
            println("(${key},${value})")
            @Assert(list1,key)
            @Assert(1,value.size)

            println("BLMPOP 1000 2 ${list1} ${list2} LEFT COUNT 5")
            response = client.blmpop(1.0, ListDirection.LEFT, 5, list1, list2)
            (key, value) = response.getOrThrow()
            println("(${key},${value})")
            @Assert(list1,key)
            @Assert(4,value.size)

            println("BLMPOP 1000 2 ${list1} ${list2} RIGHT COUNT 100")
            response = client.blmpop(1.0, ListDirection.RIGHT, 100, list1, list2)
            (key, value) = response.getOrThrow()
            println("(${key},${value})")
            @Assert(list2,key)
            @Assert(5,value.size)

            println("BLMPOP 1000 2 ${list1} ${list2} RIGHT")
            response = client.blmpop(1.0, ListDirection.RIGHT, list1, list2)
            if (let Some(response) <- response) {
                (key, value) = response
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testBlpop(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBlpop}list1"
        let list2 = "{testBlpop}list2"

        let v1 = "bar"
        let v2 = "bar1"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("BLPOP 1 ${list1}")
            var res2 = client.blpop(1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            var res1 = client.lpush(list1, v1)
            println(res1)

            println("BLPOP 1 ${list1}")
            res2 = client.blpop(1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }

            println("BLPOP 1 ${list1} ${list2}")
            res2 = client.blpop(1, list1, list2)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            res1 = client.lpush(list1, v1)
            println(res1)

            println("LPUSH ${list2} ${v2}")
            res1 = client.lpush(list2, v2)
            println(res1)

            println("BLPOP 1 ${list2} ${list1}")
            res2 = client.blpop(1, list2, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list2,key)
                @Assert(v2,value)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testBlpopDouble(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBlpopDouble}list1"
        let list2 = "{testBlpopDouble}list2"

        let v1 = "bar"
        let v2 = "bar1"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("BLPOP 0.1 ${list1}")
            var res2 = client.blpop(0.1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            var res1 = client.lpush(list1, v1)
            println(res1)

            println("BLPOP 3.2 ${list1}")
            res2 = client.blpop(3.2, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }

            println("BLPOP 0.18 ${list1} ${list2}")
            res2 = client.blpop(0.18, list1, list2)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            res1 = client.lpush(list1, v1)
            println(res1)

            println("LPUSH ${list2} ${v2}")
            res1 = client.lpush(list2, v2)
            println(res1)

            println("BLPOP 1.0 ${list2} ${list1}")
            res2 = client.blpop(1.0, list2, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list2,key)
                @Assert(v2,value)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testBlpopDoubleWithSleep(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "list1"

        let v1 = "bar"
        let v2 = "bar1"

        try {
            TestUtils.deleteKey(client, list1)

            println("BLPOP 0.1 ${list1}")
            var res2 = client.blpop(0.1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            let startTime = DateTime.now()
            spawn {
                sleep(30 * Duration.millisecond)
                let client = TestUtils.buildUnifiedRedisClient()
                println("LPUSH ${list1} ${v1}")
                var res1 = client.lpush(list1, v1)
                println(res1)
            }

            println("BLPOP 3.2 ${list1}")
            res2 = client.blpop(3.2, list1)
            let endTime = DateTime.now()
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }
            @Assert(endTime < startTime + 200*Duration.millisecond)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testBrpop(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBrpop}list1"
        let list2 = "{testBrpop}list2"
        let v1 = "a"
        let v2 = "b"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)
            println("BRPOP 1 ${list1}")
            var res2 = client.brpop(1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            var res1 = client.lpush(list1, v1)
            println(res1)

            println("BRPOP 1 ${list1}")
            res2 = client.brpop(1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }

            println("BRPOP 1 ${list1} ${list2}")
            res2 = client.brpop(1, list1, list2)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            res1 = client.lpush(list1, v1)
            println(res1)

            println("LPUSH ${list2} ${v2}")
            res1 = client.lpush(list2, v2)
            println(res1)

            println("BRPOP 1 ${list2} ${list1}")
            res2 = client.brpop(1, list2, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list2,key)
                @Assert(v2,value)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testBrpopDouble(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBrpopDouble}list1"
        let list2 = "{testBrpopDouble}list2"
        let v1 = "a"
        let v2 = "b"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("BRPOP 0.1 ${list1}")
            var res2 = client.brpop(0.1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            println("LPUSH ${list1} ${v1}")
            var res1 = client.lpush(list1, v1)
            println(res1)

            println("BRPOP 0.18 ${list1}")
            res2 = client.brpop(0.18, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }

            println("BRPOP 1.0 ${list1} ${list2}")
            res2 = client.brpop(1.0, list1, list2)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testBrpopDoubleWithSleep(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "list1"
        let v1 = "a"
        let v2 = "b"

        try {
            TestUtils.deleteKey(client, list1)

            println("BRPOP 0.1 ${list1}")
            var res2 = client.brpop(0.1, list1)
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(false)
            } else {
                println("None")
            }

            let startTime = DateTime.now()
            spawn {
                sleep(30 * Duration.millisecond)
                let client = TestUtils.buildUnifiedRedisClient()
                println("LPUSH ${list1} ${v1}")
                var res1 = client.lpush(list1, v1)
                println(res1)
            }

            println("BRPOP 0.18 ${list1}")
            res2 = client.brpop(0.18, list1)
            let endTime = DateTime.now()
            if (let Some(res2) <- res2) {
                let (key, value) = res2
                println("(${key},${value})")
                @Assert(list1,key)
                @Assert(v1,value)
            } else {
                println("None")
                @Assert(false)
            }
            @Assert(endTime < startTime + 200*Duration.millisecond)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testBrpoplpush(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testBrpoplpush}mylist1"
        let list2 = "{testBrpoplpush}mylist2"
        let v1 = "a"
        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            spawn {
                 =>
                sleep(100 * Duration.millisecond)

                println("spawn LPUSH ${list1} ${v1}")
                let client = TestUtils.buildUnifiedRedisClient()
                let res = client.lpush(list1, v1)
                println("spawn ${res}")
            }
            println("BRPOPLPUSH ${list1} ${list2} 0")
            var res = client.brpoplpush(list1, list2, 0)
            println(res)
            @Assert(v1,res)

            println("LLEN ${list2}")
            var res1 = client.llen(list2)
            println(res1)
            @Assert(1,res1)

            println("LRANGE ${list2} 0 -1")
            var res2 = client.lrange(list2, 0, -1)
            println(res2)
            @Assert(ArrayList<String>([v1]),res2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testLindex(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "1"
        let v2 = "2"
        let v3 = "3"

        try {
            TestUtils.deleteKey(client, list1)

            println("LPUSH ${list1} ${v1} ${v2} ${v3}")
            var res = client.lpush(list1, v1, v2, v3)
            println(res)

            println("LINDEX ${list1} 0")
            var res1 = client.lindex(list1, 0)
            println(res1)
            @Assert("3", res1)

            println("LINDEX ${list1} 100")
            res1 = client.lindex(list1, 100)
            println(res1)
            @Assert(None,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLinsert(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let not_exist_value = "not_exist_value"
        let v1 = "car"
        let v2 = "a"
        let v3 = "b"

        try {
            TestUtils.deleteKey(client, list1)

            println("LINSERT ${list1} BEFORE ${not_exist_value} ${v1}")
            var res = client.linsert(list1, ListPosition.BEFORE, not_exist_value, v1)
            println(res)
            @Assert(0,res)

            println("LPUSH ${list1} ${v2}")
            res = client.lpush(list1, v2)
            println(res)

            println("LINSERT ${list1} AFTER ${v2} ${v3}")
            res = client.linsert(list1, ListPosition.AFTER, v2, v3)
            println(res)
            @Assert(2,res)

            println("LRANGE ${list1} 0 100")
            var res1 = client.lrange(list1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>([v2,v3]),res1)

            println("LINSERT ${list1} BEFORE ${not_exist_value} ${v1}")
            res = client.linsert(list1, ListPosition.BEFORE, not_exist_value, v1)
            println(res)
            @Assert(-1,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLlen(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "car"
        let v2 = "car2"

        try {
            TestUtils.deleteKey(client, list1)
            println("LLEN ${list1}")
            var res = client.llen(list1)
            println(res)
            @Assert(0,res)

            println("LPUSH ${list1} ${v1} ${v2}")
            res = client.lpush(list1, v1, v2)
            println(res)

            println("LLEN ${list1}")
            res = client.llen(list1)
            println(res)
            @Assert(2,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLlenNotOnList(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "car"

        try {
            TestUtils.deleteKey(client, list1)

            println("SET ${list1} ${v1}")
            var res1 = client.set(list1, v1)
            println(res1)

            try {
                println("LLEN ${list1}")
                var res = client.llen(list1)
                println(res)
                @Assert(false)
            } catch (ex: RedisException) {
                println(ex)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLmove(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testLmove}mylist1"
        let list2 = "{testLmove}mylist2"
        let v1 = "bar1"
        let v2 = "bar2"
        let v3 = "bar3"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("RPUSH ${list1} ${v1} ${v2} ${v3}")
            var res = client.rpush(list1, v1, v2, v3)
            println(res)

            println("LMOVE ${list1} ${list2} RIGHT LEFT")
            var res1 = client.lmove(list1, list2, ListDirection.RIGHT, ListDirection.LEFT)
            println(res1)
            @Assert(v3,res1)

            println("LRANGE ${list2} 0 -1")
            var res2 = client.lrange(list2, 0, -1)
            println(res2)
            @Assert(ArrayList<String>([v3]),res2)

            println("LRANGE ${list1} 0 -1")
            res2 = client.lrange(list1, 0, -1)
            println(res2)
            @Assert(ArrayList<String>([v1,v2]),res2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testLmpop(): Unit {
        let client = redisClient.getOrThrow()
        let list1 = "{testLmpop}mylist1"
        let list2 = "{testLmpop}mylist2"
        let v1 = "one"
        let v2 = "two"
        let v3 = "three"
        let v4 = "four"
        let v5 = "five"
        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("LPUSH ${list1} ${v1} ${v2} ${v3} ${v4} ${v5}")
            var res = client.lpush(list1, v1, v2, v3, v4, v5)
            println(res)

            println("LPUSH ${list2} ${v1} ${v2} ${v3} ${v4} ${v5}")
            res = client.lpush(list2, v1, v2, v3, v4, v5)
            println(res)

            println("LMPOP 2 ${list1} ${list2} LEFT")
            var (key, values) = client.lmpop(ListDirection.LEFT, list1, list2).getOrThrow()
            println("(${key},${values})")
            @Assert(list1,key)
            @Assert(1,values.size)

            println("LMPOP 2 ${list1} ${list2} LEFT COUNT 5")
            (key, values) = client.lmpop(ListDirection.LEFT, 5, list1, list2).getOrThrow()
            println("(${key},${values})")
            @Assert(list1,key)
            @Assert(4,values.size)

            println("LMPOP 2 ${list1} ${list2} RIGHT COUNT 100")
            (key, values) = client.lmpop(ListDirection.RIGHT, 100, list1, list2).getOrThrow()
            println("(${key},${values})")
            @Assert(list2,key)
            @Assert(5,values.size)

            println("LMPOP 2 ${list1} ${list2} RIGHT")
            var response = client.lmpop(ListDirection.RIGHT, list1, list2)
            if (let Some(response) <- response) {
                (key, values) = response
                println("(${key},${values})")
                @Assert(false)
            } else {
                println("None")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testLpop(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "a"
        let v2 = "b"
        let v3 = "c"

        try {
            TestUtils.deleteKey(client, list1)

            println("LPOP ${list1}")
            var res = client.lpop(list1)
            println(res)
            @Assert(None,res)

            println("LPOP ${list1} 0")
            var res1 = client.lpop(list1, 0)
            println(res1)
            @Assert(None,res1)

            println("RPUSH ${list1} ${v1} ${v2} ${v3}")
            var res2 = client.rpush(list1, v1, v2, v3)
            println(res2)

            println("LPOP ${list1}")
            res = client.lpop(list1)
            println(res)
            @Assert("a",res)

            println("LPOP ${list1} 0")
            res1 = client.lpop(list1, 10)
            println(res1)
            @Assert(ArrayList<String>([v2,v3]),res1)

            println("LPOP ${list1}")
            res = client.lpop(list1)
            println(res)
            @Assert(None,res)

            println("LPOP ${list1} 0")
            res1 = client.lpop(list1, 10)
            println(res1)
            @Assert(None,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLpos(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "a"
        let v2 = "b"
        let v3 = "c"

        try {
            TestUtils.deleteKey(client, list1)

            println("RPUSH ${list1} ${v1} ${v2} ${v3}")
            var res = client.rpush(list1, v1, v2, v3)
            println(res)

            println("LPOS ${list1} ${v2}")
            var pos = client.lpos(list1, v2)
            println(pos)
            @Assert(1,pos)

            println("LPOS ${list1} d")
            pos = client.lpos(list1, "d")
            println(pos)
            @Assert(None,pos)

            println("RPUSH ${list1} ${v1} ${v2} ${v2}")
            res = client.rpush(list1, v1, v2, v2)
            println(res)

            println("LPOS ${list1} ${v2}")
            pos = client.lpos(list1, v2, LPosParams())
            println(pos)
            @Assert(1,pos)

            println("LPOS ${list1} ${v2} RANK 3")
            pos = client.lpos(list1, v2, LPosParams().rank(3))
            println(pos)
            @Assert(5,pos)

            println("LPOS ${list1} ${v2} RANK -2")
            pos = client.lpos(list1, v2, LPosParams().rank(-2))
            println(pos)
            @Assert(4,pos)

            println("LPOS ${list1} ${v2} RANK -5")
            pos = client.lpos(list1, v2, LPosParams().rank(-5))
            println(pos)
            @Assert(None,pos)

            println("LPOS ${list1} ${v2} RANK 1 MAXLEN 2")
            pos = client.lpos(list1, v2, LPosParams().rank(1).maxlen(2))
            println(pos)
            @Assert(1,pos)

            println("LPOS ${list1} ${v2} RANK 2 MAXLEN 2")
            pos = client.lpos(list1, v2, LPosParams().rank(2).maxlen(2))
            println(pos)
            @Assert(None,pos)

            println("LPOS ${list1} ${v2} RANK -2 MAXLEN 2")
            pos = client.lpos(list1, v2, LPosParams().rank(-2).maxlen(2))
            println(pos)
            @Assert(4,pos)

            println("LPOS ${list1} ${v2} COUNT 2")
            var posList = client.lpos(list1, v2, LPosParams(), 2)
            println(posList)
            @Assert(ArrayList<Int64>([1,4]),posList)

            println("LPOS ${list1} ${v2} COUNT 0")
            posList = client.lpos(list1, v2, LPosParams(), 0)
            println(posList)
            @Assert(ArrayList<Int64>([1,4,5]),posList)

            println("LPOS ${list1} ${v2} COUNT 0 RANK 2")
            posList = client.lpos(list1, v2, LPosParams().rank(2), 0)
            println(posList)
            @Assert(ArrayList<Int64>([4,5]),posList)

            println("LPOS ${list1} ${v2} COUNT 0 RANK 2 MAXLEN 5")
            posList = client.lpos(list1, v2, LPosParams().rank(2).maxlen(5), 0)
            println(posList)
            @Assert(ArrayList<Int64>([4]),posList)

            println("LPOS ${list1} ${v2} COUNT 0 RANK -2")
            posList = client.lpos(list1, v2, LPosParams().rank(-2), 0)
            println(posList)
            @Assert(ArrayList<Int64>([4,1]),posList)

            println("LPOS ${list1} ${v2} COUNT 0 RANK -1 MAXLEN 5")
            posList = client.lpos(list1, v2, LPosParams().rank(-1).maxlen(5), 2)
            println(posList)
            @Assert(ArrayList<Int64>([5,4]),posList)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLpush(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "bar"
        let v2 = "foo"
        try {
            TestUtils.deleteKey(client, list1)

            println("LPUSH ${list1} ${v1}")
            var res = client.lpush(list1, v1)
            println(res)
            @Assert(1,res)

            println("LPUSH ${list1} ${v2}")
            res = client.lpush(list1, v2)
            println(res)
            @Assert(2,res)

            println("LPUSH ${list1} ${v1} ${v2}")
            res = client.lpush(list1, v1, v2)
            println(res)
            @Assert(4,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLpushx(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "bar"
        let v2 = "foo"
        let v3 = "a"
        let v4 = "b"
        try {
            TestUtils.deleteKey(client, list1)

            println("LPUSHX ${list1} ${v1}")
            var res = client.lpushx(list1, v1)
            println(res)
            @Assert(0,res)

            println("LPUSH ${list1} ${v3}")
            res = client.lpush(list1, v3)
            println(res)

            println("LPUSHX ${list1} ${v4}")
            res = client.lpushx(list1, v4)
            println(res)
            @Assert(2,res)

            println("LPUSHX  ${list1} ${v1} ${v2}")
            res = client.lpushx(list1, v1, v2)
            println(res)
            @Assert(4,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLrange(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let v1 = "a"
        let v2 = "b"
        let v3 = "c"

        try {
            TestUtils.deleteKey(client, list1)
            println("LRANGE ${list1} 0 20")
            var res = client.lrange(list1, 0, 20)
            println(res)
            @Assert(ArrayList<String>(),res)

            println("RPUSH ${list1} ${v1} ${v2} ${v3}")
            var res1 = client.rpush(list1, v1, v2, v3)
            println(res1)

            println("LRANGE ${list1} 0 20")
            res = client.lrange(list1, 0, 20)
            println(res)
            @Assert(ArrayList<String>([v1,v2,v3]),res)

            println("LRANGE ${list1} 0 20")
            res = client.lrange(list1, 0, 20)
            println(res)
            @Assert(ArrayList<String>([v1,v2,v3]),res)

            println("LRANGE ${list1}  1 2")
            res = client.lrange(list1, 1, 2)
            println(res)
            @Assert(ArrayList<String>([v2,v3]),res)

            println("LRANGE ${list1} 2 1")
            res = client.lrange(list1, 2, 1)
            println(res)
            @Assert(ArrayList<String>(),res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLrem(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"
        let list2 = "mylist2"
        let not_exist_value = "not_exist_value"

        try {
            TestUtils.deleteKey(client, list1)
            println("RPUSH ${list1} hello")
            var res1 = client.lpush(list1, "hello")
            println(res1)

            println("RPUSH ${list1} hello")
            res1 = client.lpush(list1, "hello")
            println(res1)

            println("RPUSH ${list1} x")
            res1 = client.lpush(list1, "x")
            println(res1)

            println("RPUSH ${list1} hello")
            res1 = client.lpush(list1, "hello")
            println(res1)

            println("RPUSH ${list1} c")
            res1 = client.lpush(list1, "c")
            println(res1)

            println("RPUSH ${list1} b")
            res1 = client.lpush(list1, "b")
            println(res1)

            println("RPUSH ${list1} a")
            res1 = client.lpush(list1, "a")
            println(res1)

            println("LREM ${list1} -2 hello")
            var res = client.lrem(list1, -2, "hello")
            println(res)
            @Assert(2,res)

            println("LRANGE ${list1} 0 1000")
            var res2 = client.lrange(list1, 0, 1000)
            println(res2)
            @Assert(ArrayList<String>(["a","b","c","hello","x"]),res2)

            println("LREM ${list2} 100 ${not_exist_value}")
            res = client.lrem(list2, 100, not_exist_value)
            println(res)
            @Assert(0,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLset(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"

        try {
            TestUtils.deleteKey(client, list1)
            println("RPUSH ${list1} 1 2 3")
            var res1 = client.lpush(list1, "1", "2", "3")
            println(res1)

            println("LSET ${list1} 1 mylist2")
            var res = client.lset(list1, 1, "mylist2")
            println(res)
            @Assert("OK",res)

            println("LRANGE ${list1} 0 200")
            var res3 = client.lrange(list1, 0, 200)
            println(res3)
            @Assert(ArrayList<String>(["3","mylist2","1"]),res3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testLtrim(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"

        try {
            TestUtils.deleteKey(client, list1)

            println("RPUSH ${list1} 1 2 3")
            var res1 = client.lpush(list1, "1", "2", "3")
            println(res1)
            println("LTRIM ${list1} 0 1")
            var res = client.ltrim(list1, 0, 1)
            println(res)
            @Assert("OK",res)

            println("LLEN ${list1}")
            res1 = client.llen(list1)
            println(res1)
            @Assert(2,res1)

            println("LRANGE ${list1} 0 200")
            var res2 = client.lrange(list1, 0, 200)
            println(res2)
            @Assert(ArrayList<String>(["3","2"]),res2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testRpop(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "mylist1"

        try {
            TestUtils.deleteKey(client, list1)

            println("RPOP ${list1}")
            var res = client.rpop(list1)
            println(res)
            @Assert(None,res)

            println("RPOP ${list1} 0")
            var res1 = client.rpop(list1, 0)
            println(res1)
            @Assert(None,res1)

            println("RPUSH ${list1} a b c")
            var res2 = client.rpush(list1, "a", "b", "c")
            println(res2)

            println("RPOP ${list1}")
            res = client.rpop(list1)
            println(res)
            @Assert("c",res)

            println("RPOP ${list1} 10")
            res1 = client.rpop(list1, 10)
            println(res1)
            @Assert(ArrayList<String>(["b","a"]),res1)

            println("RPOP ${list1}")
            res = client.rpop(list1)
            println(res)
            @Assert(None,res)

            println("RPOP ${list1} 0")
            res1 = client.rpop(list1, 0)
            println(res1)
            @Assert(None,res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testRpoplpush(): Unit {
        let client = redisClient.getOrThrow()

        let list1 = "{testRpoplpush}mylist1"
        let list2 = "{testRpoplpush}mylist2"
        let list3 = "{testRpoplpush}"

        try {
            TestUtils.deleteKey(client, list1)
            TestUtils.deleteKey(client, list2)

            println("RPUSH ${list1} a b c")
            var res2 = client.rpush(list1, "a", "b", "c")
            println(res2)

            println("RPUSH ${list2} ${list1} ${list2} ")
            res2 = client.rpush(list2, list1, list2)
            println(res2)

            println("RPOPLPUSH ${list1} ${list2}")
            var res = client.rpoplpush(list1, list2)
            println(res)
            @Assert("c",res)

            println("RPOPLPUSH ${list3} ${list2}")
            res = client.rpoplpush(list3, list2)
            println(res)
            @Assert(None,res)

            println("LRANGE ${list1} 0 100")
            var res1 = client.lrange(list1, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["a","b"]),res1)

            println("LRANGE ${list2} 0 100")
            res1 = client.lrange(list2, 0, 100)
            println(res1)
            @Assert(ArrayList<String>(["c",list1,list2]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)

            TestUtils.deleteKey(client, list2)
        }
    }

    @TestCase
    public func testRpush(): Unit {
        let client = redisClient.getOrThrow()
        let list1 = "mylist1"
        try {
            TestUtils.deleteKey(client, list1)

            println("RPUSH ${list1} a")
            var res = client.rpush(list1, "a")
            println(res)
            @Assert(1,res)

            println("RPUSH  ${list1} b")
            res = client.rpush(list1, "b")
            println(res)
            @Assert(2,res)

            println("RPUSH  ${list1} c d")
            res = client.rpush(list1, "c", "d")
            println(res)
            @Assert(4,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }

    @TestCase
    public func testRpushx(): Unit {
        let client = redisClient.getOrThrow()
        let list1 = "mylist1"
        try {
            TestUtils.deleteKey(client, list1)

            println("RPUSHX ${list1} a")
            var res = client.rpushx(list1, "a")
            println(res)
            @Assert(0,res)

            println("RPUSH ${list1} a")
            res = client.rpush(list1, "a")
            println(res)

            println("RPUSHX ${list1} a")
            res = client.rpushx(list1, "b")
            println(res)
            @Assert(2,res)

            println("RPUSHX ${list1} c d")
            res = client.rpushx(list1, "c", "d")
            println(res)
            @Assert(4,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, list1)
        }
    }
}
