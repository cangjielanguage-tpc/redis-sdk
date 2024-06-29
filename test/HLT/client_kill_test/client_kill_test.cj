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

from std import convert.Parsable
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.RedisClient
from redis_sdk import redis.client.RedisClientBuilder
from redis_sdk_test_utils import utils.TestUtils

@Test
public class ClientKillCommandTests {
    private var redisClient: ?RedisClient = None<RedisClient>

    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    /**
     * 测试CLIENT KILL命令
     *
     * 前提条件：需要手动启动一些客户端
     */
    @TestCase
    public func testClientKill() {
        let client = redisClient.getOrThrow()
        try {
            println("CLIENT KILL")
            /* 依次放开注释测试不同的参数组合 */
            let result = client.clientKill("127.0.0.1", 58526)
            // let result = client.clientKill("127.0.0.1:58526")
            // let result = client.clientKill(ClientKillParams().clientType(ClientType.NORMAL))
            // let result = client.clientKill(ClientKillParams().addr("127.0.0.1:58532"))
            // let result = client.clientKill(ClientKillParams().laddr("127.0.0.1:6379"))
            // let result = client.clientKill(ClientKillParams().user("default"))
            // let result = client.clientKill(ClientKillParams().skipMe(true))
            // let result = client.clientKill(ClientKillParams().clientType(ClientType.NORMAL).user("default"))
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
