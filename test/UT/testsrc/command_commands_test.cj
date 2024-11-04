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
public class CommandCommandsTest {
    private var redisClient: ?RedisClient = None<RedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    @TestCase
    public func testCommandCount() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND COUNT")
            var result = client.commandCount()
            println(result)

            @Assert(result > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandDocs() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND DOCS GET")
            var result = client.commandDocs("GET")
            @Assert(result.size == 1)

            var commandDoc = result.get("get").getOrThrow()
            println(commandDoc)

            result = client.commandDocs("GET", "SET")
            @Assert(result.size == 2)

            commandDoc = result.get("get").getOrThrow()
            println(commandDoc)

            commandDoc = result.get("set").getOrThrow()
            println(commandDoc)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandGetKeys() {
        let client = redisClient.getOrThrow()
        let msetKey1 = "msetKey1"
        let msetValue1 = "msetValue1"
        let msetKey2 = "msetKey2"
        let msetValue2 = "msetValue2"
        let msetKey3 = "msetKey3"
        let msetValue3 = "msetValue3"
        try {
            println(
                "COMMAND GETKEYS MSET ${msetKey1} ${msetValue1} ${msetKey2} ${msetValue2} ${msetKey3} ${msetValue3}")
            var result = client.commandGetKeys("MSET", msetKey1, msetValue1, msetKey2, msetValue2, msetKey3, msetValue3)
            println(result)
            @Assert(result.size == 3)
            @Assert(result.toArray(), [msetKey1, msetKey2, msetKey3])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandGetKeysAndFlags() {
        let client = redisClient.getOrThrow()
        let msetKey1 = "msetKey1"
        let msetValue1 = "msetValue1"
        let msetKey2 = "msetKey2"
        let msetValue2 = "msetValue2"
        let msetKey3 = "msetKey3"
        let msetValue3 = "msetValue3"
        try {
            println(
                "COMMAND GETKEYSANDFLAGS MSET ${msetKey1} ${msetValue1} ${msetKey2} ${msetValue2} ${msetKey3} ${msetValue3}"
            )
            var result = client.commandGetKeysAndFlags(
                "MSET",
                msetKey1,
                msetValue1,
                msetKey2,
                msetValue2,
                msetKey3,
                msetValue3
            )
            for ((key, flags) in result) {
                println(key)
                println(flags)
            }
            @Assert(result.size == 3)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandInfo() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND INFO GET")
            var result = client.commandInfo("GET")
            for ((key, commandInfo) in result) {
                println(key)
                println(commandInfo)
            }
            @Assert(result.size == 1)

            println("COMMAND INFO MGET SET")
            result = client.commandInfo("MGET", "SET")
            for ((key, commandInfo) in result) {
                println(key)
                println(commandInfo)
            }
            @Assert(result.size == 2)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandList() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND LIST")
            var result = client.commandList()
            var index = 0
            for (command in result) {
                index++
                println("${index}) " + command)
            }
            @Assert(result.size > 1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandListFilterByAclCat() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND LIST ")
            var result = client.commandListFilterBy(CommandListFilterByParams().filterByAclCat("connection"))
            var index = 0
            for (command in result) {
                index++
                println("${index}) " + command)
            }
            @Assert(result.size > 1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandListFilterByPattern() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND LIST ")
            var result = client.commandListFilterBy(CommandListFilterByParams().filterByPattern("client*"))
            var index = 0
            for (command in result) {
                index++
                println("${index}) " + command)
            }
            @Assert(result.size > 1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testCommandListFilterByModule() {
        let client = redisClient.getOrThrow()
        try {
            println("COMMAND LIST ")
            var result = client.commandListFilterBy(CommandListFilterByParams().filterByModule("ReJSON"))
            var index = 0
            for (command in result) {
                index++
                println("${index}) " + command)
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
