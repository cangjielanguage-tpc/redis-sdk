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

/**
 * 测试RESET命令。
 *
 * RESET命令会重置连接，并将RESP协议更改为RESP2协议，需要使用单独的用例测试。
 */
@Test
public class ResetCommandTests {
    private var redisClient: ?RedisClient = None<RedisClient>

    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    @TestCase
    public func testReset(): Unit {
        let client = redisClient.getOrThrow()

        try {
            println("RESET")
            let result = client.reset()
            println(result)
            @Assert(result, "RESET")
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // RESET命令执行后，需要重新登录
                if (let Some(password) <- TestUtils.getPassword()) {
                    let result = client.auth(password)
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }
}
