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
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.convert.*
import std.sort.*
import redis_sdk.client.api.*
import redis_sdk.client.RedisClient
import redis_sdk_test_utils.utils.TestUtils

@Test
public class ConfigCommandsTest {
    private var redisClient: ?RedisClient = None<RedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    @TestCase
    public func testConfigGet(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("CONFIG GET slowlog-max-len loglevel")
            var configs = client.configGet("slowlog-max-len", "loglevel")
            println(configs)

            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testConfigSet(): Unit {
        let client = redisClient.getOrThrow()
        var oldSlowlogMaxLen = "128"
        try {
            println("CONFIG GET slowlog-max-len")
            var configs = client.configGet("slowlog-max-len")
            println(configs)
            for ((k, v) in configs) {
                if (k == "slowlog-max-len") {
                    oldSlowlogMaxLen = v
                }
            }

            println("CONFIG SET slowlog-max-len 256")
            var result = client.configSet("slowlog-max-len", "256")
            println(result)
            @Assert(result, "OK")

            configs = client.configGet("slowlog-max-len")
            @Assert(configs.values().toArray(), ["256"])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // 还原默认值
                println("CONFIG SET slowlog-max-len ${oldSlowlogMaxLen}")
                var result = client.configSet("slowlog-max-len", oldSlowlogMaxLen)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testConfigSetWithArray(): Unit {
        let client = redisClient.getOrThrow()
        var oldSlowlogMaxLen = "128"
        var oldLogLevel = "notice"
        try {
            println("CONFIG GET slowlog-max-len loglevel")
            var configs = client.configGet("slowlog-max-len", "loglevel")
            println(configs)
            for ((k, v) in configs) {
                if (k == "slowlog-max-len") {
                    oldSlowlogMaxLen = v
                } else if (k == "loglevel") {
                    oldLogLevel = v
                }
            }

            println("CONFIG SET slowlog-max-len 256 loglevel verbose")
            var result = client.configSet("slowlog-max-len", "256", "loglevel", "verbose")
            println(result)
            @Assert(true)

            configs = client.configGet("slowlog-max-len", "loglevel")
            println(configs)
            let configValues = ArrayList<String>(configs.values())
            configValues.sort()
            @Assert(configValues.toArray(), ["256", "verbose"])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // 还原默认值
                println("CONFIG SET slowlog-max-len ${oldSlowlogMaxLen} loglevel ${oldLogLevel}")
                var result = client.configSet("slowlog-max-len", oldSlowlogMaxLen, "loglevel", oldLogLevel)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testConfigSetWithMap(): Unit {
        let client = redisClient.getOrThrow()
        var oldSlowlogMaxLen = "128"
        var oldLogLevel = "notice"
        try {
            println("CONFIG GET slowlog-max-len loglevel")
            var configs = client.configGet("slowlog-max-len", "loglevel")
            println(configs)
            for ((k, v) in configs) {
                if (k == "slowlog-max-len") {
                    oldSlowlogMaxLen = v
                } else if (k == "loglevel") {
                    oldLogLevel = v
                }
            }

            println("CONFIG SET [(slowlog-max-len, 256), (loglevel, verbose)]")
            let map = HashMap<String, String>()
            map.add("slowlog-max-len", "256")
            map.add("loglevel", "verbose")
            var result = client.configSet(map)
            println(result)
            @Assert(true)

            configs = client.configGet("slowlog-max-len", "loglevel")
            println(configs)
            let configValues = ArrayList<String>(configs.values())
            configValues.sort()
            @Assert(configValues.toArray(), ["256", "verbose"])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // 还原默认值
                println("CONFIG SET slowlog-max-len ${oldSlowlogMaxLen} loglevel ${oldLogLevel}")
                var result = client.configSet("slowlog-max-len", oldSlowlogMaxLen, "loglevel", oldLogLevel)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testConfigResetStat(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("CONFIG RESETSTAT")
            var result = client.configResetStat()
            println(result)

            @Assert(result, "OK")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    // @TestCase
    public func testConfigRewrite(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("CONFIG REWRITE")
            var result = client.configRewrite()
            println(result)

            @Assert(result, "OK")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
