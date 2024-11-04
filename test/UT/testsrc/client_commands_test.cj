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
public class ClientCommandsTest {
    private var redisClient: ?RedisClient = None<RedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    @TestCase
    public func testClientSetname() {
        let client = redisClient.getOrThrow()

        let clientName = "myclient"
        try {
            println("CLIENT GETNAME")
            var result = client.clientGetname()
            println(result)
            @Assert(result, None)

            println("CLIENT SETNAME ${clientName}")
            var satus = client.clientSetname(clientName)
            println(satus)

            println("CLIENT GETNAME")
            result = client.clientGetname()
            println(result)
            @Assert(result, clientName)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                println("CLIENT SETNAME \"\"")
                var satus = client.clientSetname("")
                println(satus)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientList() {
        let client = redisClient.getOrThrow()

        let client2 = TestUtils.buildRedisClient()
        try {
            println("CLIENT LIST")
            var result = client.clientList()
            println(result)

            println("CLIENT ID")
            var id1 = client.clientId()
            println(id1)

            println("CLIENT LIST TYPE NORMAL")
            result = client.clientList(ClientType.NORMAL)
            println(result)

            println("CLIENT ID")
            var id2 = client2.clientId()
            println(id2)

            println("CLIENT LIST ID ${id1} ${id2}")
            result = client.clientList(id1, id2)
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // client2.close()
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientSetInfo() {
        let client = redisClient.getOrThrow()

        let libname = "mylibname"
        let libver = "3.5"
        try {
            println("CLIENT INFO")
            var result = client.clientInfo()
            println(result)

            println("CLIENT SETINFO lib-name ${libname}")
            var status = client.clientSetInfo(ClientAttributeOption.LIB_NAME, libname)
            println(status)

            println("CLIENT SETINFO lib-ver ${libver}")
            status = client.clientSetInfo(ClientAttributeOption.LIB_VER, libver)
            println(status)

            println("CLIENT INFO")
            result = client.clientInfo()
            println(result)
            @Assert(result.contains("lib-name=${libname}"))
            @Assert(result.contains("lib-ver=${libver}"))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                println("CLIENT SETINFO lib-name \"\"")
                var status = client.clientSetInfo(ClientAttributeOption.LIB_NAME, libname)
                println(status)

                println("CLIENT SETINFO lib-ver \"\"")
                status = client.clientSetInfo(ClientAttributeOption.LIB_VER, libver)
                println(status)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientPause() {
        let client = redisClient.getOrThrow()

        // 使用较小的暂停时间，避免sentinel主从切换
        let pauseTimeMills = 300
        try {
            println("CLIENT PAUSE ${pauseTimeMills}")
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            var result = client.clientPause(pauseTimeMills)
            println(result)

            println("CLIENT ID")
            var id = client.clientId()
            println(id)

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            @Assert(end - begin >= pauseTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClientPauseALL() {
        let client = redisClient.getOrThrow()

        // 使用较小的暂停时间，避免sentinel主从切换
        let pauseTimeMills = 300
        try {
            println("CLIENT PAUSE ${pauseTimeMills} ALL")
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            var result = client.clientPause(pauseTimeMills, ClientPauseMode.ALL)
            println(result)

            println("CLIENT ID")
            var id = client.clientId()
            println(id)

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Pause time: ${end - begin} milliseconds")
            @Assert(end - begin >= pauseTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClientPauseWrite() {
        let client = redisClient.getOrThrow()

        // 使用较小的暂停时间，避免sentinel主从切换
        let pauseTimeMills = 300
        try {
            println("CLIENT PAUSE ${pauseTimeMills} WRITE")
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            var result = client.clientPause(pauseTimeMills, ClientPauseMode.WRITE)
            println(result)

            println("eval return 2")
            var setResult = client.eval("return 2")

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Pause time: ${end - begin} milliseconds")
            @Assert(end - begin >= pauseTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClientUnPause() {
        let client = redisClient.getOrThrow()

        let pauseTimeMills = 30000
        let otherClients = ArrayList<RedisClient>()
        try {
            println("CLIENT PAUSE ${pauseTimeMills} WRITE")
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            var result = client.clientPause(pauseTimeMills, ClientPauseMode.WRITE)
            println(result)

            spawn {
                //  先启动另一个客户端，然后在调用set卡住
                let client2 = TestUtils.buildRedisClient()
                // 使用较小的暂停时间，避免sentinel主从切换
                sleep(Duration.millisecond * 300)
                otherClients.append(client2)
                client2.clientUnpause()
            }

            println("eval return 2")
            var setResult = client.eval("return 2")

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Pause time: ${end - begin} milliseconds")
            @Assert(end - begin < pauseTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                for (redisClient in otherClients) {
                    redisClient.close()
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientUnBlock() {
        let client = redisClient.getOrThrow()

        let blockTimeMills = 30000
        let clientBlockListKey1 = "clientBlockListKey1"
        let otherClients = ArrayList<RedisClient>()
        try {
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            let clientId = client.clientId()
            spawn {
                //  先启动另一个客户端
                let client2 = TestUtils.buildRedisClient()
                // 使用较小的暂停时间，避免sentinel主从切换
                sleep(Duration.millisecond * 300)
                otherClients.append(client2)
                client2.clientUnblock(clientId)
            }

            try {
                println("BLPOP ${blockTimeMills}")
                var result = client.blpop(blockTimeMills, clientBlockListKey1)
                if (let Some((listName, entry)) <- result) {
                    println(listName)
                    println(entry)
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Block time: ${end - begin} milliseconds")
            @Assert(end - begin < blockTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(clientBlockListKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                for (redisClient in otherClients) {
                    redisClient.close()
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientUnBlockTimeout() {
        let client = redisClient.getOrThrow()

        let blockTimeMills = 30000
        let clientBlockListKey1 = "clientBlockListKey1"
        let otherClients = ArrayList<RedisClient>()
        try {
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            let clientId = client.clientId()
            spawn {
                //  先启动另一个客户端
                let client2 = TestUtils.buildRedisClient()
                // 使用较小的暂停时间，避免sentinel主从切换
                sleep(Duration.millisecond * 300)
                otherClients.append(client2)
                client2.clientUnblock(clientId, UnblockType.TIMEOUT)
            }

            try {
                println("CLIENT BLPOP ${blockTimeMills}")
                var result = client.blpop(blockTimeMills, clientBlockListKey1)
                if (let Some((listName, entry)) <- result) {
                    println(listName)
                    println(entry)
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Block time: ${end - begin} milliseconds")
            @Assert(end - begin < blockTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(clientBlockListKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                for (redisClient in otherClients) {
                    redisClient.close()
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientUnBlockError() {
        let client = redisClient.getOrThrow()

        let blockTimeMills = 30000
        let clientBlockListKey1 = "clientBlockListKey1"
        let otherClients = ArrayList<RedisClient>()
        try {
            let begin = DateTime.now().toUnixTimeStamp().toMilliseconds()
            let clientId = client.clientId()
            spawn {
                //  先启动另一个客户端
                let client2 = TestUtils.buildRedisClient()
                // 使用较小的暂停时间，避免sentinel主从切换
                sleep(Duration.millisecond * 300)
                otherClients.append(client2)
                client2.clientUnblock(clientId, UnblockType.ERROR)
            }

            try {
                println("CLIENT BLPOP ${blockTimeMills}")
                var result = client.blpop(blockTimeMills, clientBlockListKey1)
                if (let Some((listName, entry)) <- result) {
                    println(listName)
                    println(entry)
                }
            } catch (ex: Exception) {
                // UnblockType.ERROR 应抛出异常
                @Assert(true)
                ex.printStackTrace()
            }

            let end = DateTime.now().toUnixTimeStamp().toMilliseconds()
            println("Block time: ${end - begin} milliseconds")
            @Assert(end - begin < blockTimeMills)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(clientBlockListKey1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }

            try {
                for (redisClient in otherClients) {
                    redisClient.close()
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testClientNoTouch() {
        let client = redisClient.getOrThrow()

        try {
            println("CLIENT NO-TOUCH ON")
            var result = client.clientNoTouchOn()
            println(result)

            println("CLIENT NO-TOUCH OFF")
            result = client.clientNoTouchOff()
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClientNoEvict() {
        let client = redisClient.getOrThrow()

        try {
            println("CLIENT NO-EVICT ON")
            var result = client.clientNoEvictOn()
            println(result)

            println("CLIENT NO-EVICT OFF")
            result = client.clientNoEvictOff()
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
