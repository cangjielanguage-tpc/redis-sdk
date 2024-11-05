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

package shutdown_params_test

import std.convert.Parsable
import std.unittest.*
import std.unittest.testmacro.*
import std.time.*
import redis_sdk.client.api.*
import redis_sdk.client.commands.*
import redis_sdk.client.RedisClient
import redis_sdk.client.RedisClientBuilder
import redis_sdk_test_utils.utils.TestUtils

@Test
public class ShutdownWithParamsCommandTests {
    private var redisClient: ?RedisClient = None<RedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
    }

    /**
     * 测试带参数的SHUTDOWN命令，测试后需要手动重启Redis服务端
     */
    @TestCase
    public func testShutdownWithParam() {
        let client = redisClient.getOrThrow()
        try {
            println("SHUTDOWN")
            /* 依次放开注释测试不同的参数组合 */
            //client.shutdown(SaveMode.NOSAVE)
            //client.shutdown(SaveMode.SAVE)

            //client.shutdown(ShutdownParams().now())
            //client.shutdown(ShutdownParams().force())
            //client.shutdown(ShutdownParams().now().force())

            //client.shutdown(ShutdownParams().saveMode(SaveMode.NOSAVE))
            //client.shutdown(ShutdownParams().saveMode(SaveMode.NOSAVE).now())
            //client.shutdown(ShutdownParams().saveMode(SaveMode.NOSAVE).force())
            client.shutdown(ShutdownParams().saveMode(SaveMode.NOSAVE).now().force())

            //client.shutdown(ShutdownParams().saveMode(SaveMode.SAVE))
            //client.shutdown(ShutdownParams().saveMode(SaveMode.SAVE).now())
            //client.shutdown(ShutdownParams().saveMode(SaveMode.SAVE).force())
            //client.shutdown(ShutdownParams().saveMode(SaveMode.SAVE).now().force())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }

        try {
            println("PING")
            let result = client.ping()
            println(result)
            @Assert(false)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(true)
        }
    }
}
