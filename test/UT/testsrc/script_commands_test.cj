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
public class ScriptCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testEvalMultiBulk(): Unit {
        let client = redisClient.getOrThrow()
        let script = "return {KEYS[1],KEYS[2],ARGV[1],ARGV[2],ARGV[3]}"
        let key1 = "{testEvalMultiBulk}key1"
        let key2 = "{testEvalMultiBulk}key2"
        let keys = ArrayList<String>()
        let args = ArrayList<String>()

        try {
            println("eval ${script}")
            keys.append(key1)
            keys.append(key2)
            args.append("first")
            args.append("second")
            args.append("third")
            var result = client.eval(script, keys, args).getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                @Assert(result.size,5)
                if (let Some(v) <- (result[0].getOrThrow() as String)) {
                    @Assert(v,key1)
                }
                if (let Some(v) <- (result[1].getOrThrow() as String)) {
                    @Assert(v,key2)
                }
                if (let Some(v) <- (result[2].getOrThrow() as String)) {
                    @Assert(v,"first")
                }
                if (let Some(v) <- (result[3].getOrThrow() as String)) {
                    @Assert(v,"second")
                }
                if (let Some(v) <- (result[4].getOrThrow() as String)) {
                    @Assert(v,"third")
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalBulk(): Unit {
        let client = redisClient.getOrThrow()
        let script = "return KEYS[1]"
        let keys = ArrayList<String>()
        let args = ArrayList<String>()
        keys.append("key1")
        args.append("first")
        try {
            println("eval ${script}")
            var result = client.eval(script, keys, args).getOrThrow()
            if (let Some(result) <- (result as String)) {
                @Assert(result,"key1")
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalInt(): Unit {
        let client = redisClient.getOrThrow()
        let script = "return 2"
        let keys = ArrayList<String>()
        keys.append("key1")
        try {
            println("eval ${script}")
            var result = client.eval(script, keys, ArrayList<String>()).getOrThrow()
            if (let Some(result) <- (result as Int64)) {
                @Assert(result,2)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalNestedLists(): Unit {
        let client = redisClient.getOrThrow()
        let script = "return { {KEYS[1]} , {2} }"

        try {
            println("eval ${script}")
            var result = client.eval(script, 1, "key1").getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                if (let Some(v) <- (result[0].getOrThrow() as ArrayList<?Any>)) {
                    if (let Some(vv) <- (v[0].getOrThrow() as String)) {
                        @Assert(vv,"key1")
                    }
                }
                if (let Some(v) <- (result[1].getOrThrow() as ArrayList<?Any>)) {
                    if (let Some(vv) <- (v[0].getOrThrow() as Int64)) {
                        @Assert(vv,2)
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalNoArgs(): Unit {
        let client = redisClient.getOrThrow()

        let script = "return KEYS[1]"
        let keys = ArrayList<String>()
        keys.append("key1")
        try {
            println("eval ${script}")
            var result = client.eval(script, keys, ArrayList<String>()).getOrThrow()
            if (let Some(result) <- (result as String)) {
                @Assert(result,"key1")
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalReadonly(): Unit {
        let client = redisClient.getOrThrow()

        let script = "return KEYS[1]"
        let keys = ArrayList<String>()
        let args = ArrayList<String>()
        keys.append("key1")
        args.append("first")
        try {
            println("evalReadonly ${script}")
            client.scriptLoad(script)
            var result = client.evalReadonly(script, keys, args).getOrThrow()
            if (let Some(result) <- (result as String)) {
                @Assert(result,"key1")
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testEvalSha(): Unit {
        let client = redisClient.getOrThrow()
        let key = "foo"
        let value = "bar"
        let script = "return redis.call('get','foo')"

        try {
            TestUtils.deleteKey(client, key)
            client.set(key, value)
            client.scriptLoad(script)
            client.eval(script)
            var result = client.evalsha("6b1bf486c81ceb7edf3c093f4c48582e38c0e791").getOrThrow()
            if (let Some(result) <- (result as String)) {
                @Assert(result,value)
            } else {
                @Assert(false)
            }

            try {
                client.evalsha("ffffffffffffffffffffffffffffffffffffffff")
                @Assert(false)
            } catch (ex: RedisException) {
                @Assert(true)
                println("GET RedisException ${ex.message}")
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testEvalshaReadonly(): Unit {
        let client = redisClient.getOrThrow()
        let key = "foo"
        let value = "bar"
        let script = "return redis.call('get','foo')"

        try {
            TestUtils.deleteKey(client, key)
            client.set(key, value)
            client.scriptLoad(script)
            client.eval(script)
            var result = client.evalshaReadonly(
                "6b1bf486c81ceb7edf3c093f4c48582e38c0e791",
                ArrayList<String>(),
                ArrayList<String>()
            ).getOrThrow()
            if (let Some(result) <- (result as String)) {
                @Assert(result,value)
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testScriptFlush(): Unit {
        let client = redisClient.getOrThrow()
        let key = "foo"
        let value = "bar"
        let script = "return redis.call('get','foo')"

        try {
            TestUtils.deleteKey(client, key)
            client.set(key, value)
            client.scriptLoad(script)
            client.eval(script)
            client.scriptFlush()
            var flag = client.scriptExists("6b1bf486c81ceb7edf3c093f4c48582e38c0e791")
            @Assert(flag,false)
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (v.startsWith("The return value is different from other nodes")) {
                    @Assert(true)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testScriptFlushMode(): Unit {
        let client = redisClient.getOrThrow()
        let key = "foo"
        let value = "bar"
        let script = "return redis.call('get','foo')"
        let sha1 = "6b1bf486c81ceb7edf3c093f4c48582e38c0e791"

        try {
            TestUtils.deleteKey(client, key)
            client.set(key, value)
            client.scriptLoad(script)
            client.eval(script)
            @Assert(client.scriptExists(sha1),true)
            client.scriptFlush(FlushMode.SYNC)
            @Assert(client.scriptExists(sha1),false)
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (v.startsWith("The return value is different from other nodes")) {
                    @Assert(true)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testScriptExists(): Unit {
        let client = redisClient.getOrThrow()
        try {
            client.scriptLoad("return redis.call('get','foo')")
            var result = client.scriptExists(
                "ffffffffffffffffffffffffffffffffffffffff",
                "6b1bf486c81ceb7edf3c093f4c48582e38c0e791"
            )
            @Assert(result[0],false)
            @Assert(result[1],true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testScriptLoad(): Unit {
        let client = redisClient.getOrThrow()

        try {
            client.scriptLoad("return redis.call('get','foo')")
            @Assert(client.scriptExists("6b1bf486c81ceb7edf3c093f4c48582e38c0e791"),true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testScriptKill(): Unit {
        let client = redisClient.getOrThrow()

        try {
            client.scriptKill()
        } catch (ex: RedisException) {
            println("GET RedisException ${ex.message}")
            var message: String = ex.message
            if (message.contains("No scripts in execution right now.")) {
                @Assert(true)
            }
        }
    }

    @TestCase
    public func testScriptEvalReturnNullValues(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "{testScriptEvalReturnNullValues}key1"
        let key2 = "{testScriptEvalReturnNullValues}key2"
        let script = "return {redis.call('hget',KEYS[1],ARGV[1]),redis.call('hget',KEYS[2],ARGV[2])}"
        try {
            client.del(key1)
            client.del(key2)
            var result = client.eval(script, 2, key1, key2, "1", "2").getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                @Assert(result.size,2)
                if (let None <- result[0]) {
                    @Assert(true)
                }
                if (let None <- result[1]) {
                    @Assert(true)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testScriptEvalShaReturnNullValues(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "{testScriptEvalShaReturnNullValues}key1"
        let key2 = "{testScriptEvalShaReturnNullValues}key2"
        let script = "return {redis.call('hget',KEYS[1],ARGV[1]),redis.call('hget',KEYS[2],ARGV[2])}"
        try {
            client.del(key1)
            client.del(key2)
            var sha1 = client.scriptLoad(script)
            var result = client.evalsha(sha1, 2, key1, key2, "1", "2").getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                @Assert(result.size,2)
                if (let None <- result[0]) {
                    @Assert(true)
                }
                if (let None <- result[1]) {
                    @Assert(true)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testScriptEvalShaReturnValues(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "{testScriptEvalShaReturnValues}foo"
        let key2 = "{testScriptEvalShaReturnValues}foobar"
        let field1 = "foo1"
        let fieldValue1 = "bar1"
        let field2 = "foo2"
        let fieldValue2 = "bar2"
        let script = "return {redis.call('hget',KEYS[1],ARGV[1]),redis.call('hget',KEYS[2],ARGV[2])}"
        try {
            client.del(key1)
            client.del(key2)

            client.hset(key1, field1, fieldValue1)
            client.hset(key2, field2, fieldValue2)
            var sha1 = client.scriptLoad(script)
            var result = client.evalsha(sha1, ArrayList<String>([key1, key2]), ArrayList<String>([field1, field2])).
                getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                @Assert(result.size,2)
                if (let Some(v) <- (result[0].getOrThrow() as String)) {
                    @Assert(v,fieldValue1)
                }
                if (let Some(v) <- (result[1].getOrThrow() as String)) {
                    @Assert(v,fieldValue2)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }
}
