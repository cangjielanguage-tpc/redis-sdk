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
public class AclSaveLoadCommandTests {
    private var redisClient: ?RedisClient = None<RedisClient>

    private let user = "acl_load_save_user1"
    private let password = "acl_load_save_password"

    protected func beforeAll(): Unit {
        redisClient = TestUtils.getRedisClient()
        try {
            let client = redisClient.getOrThrow()
            println("ACL SETUSER ${user}  allkeys on +@all >${password}")
            var setUserResult = client.aclSetUser(user, "allkeys", "on", "+@all", ">${password}")
            println(setUserResult)
        } catch (ex: Exception) {
            ex.printStackTrace()
        }
    }

    protected func afterAll(): Unit {
        let client = redisClient.getOrThrow()
        try {
            // 切换为default用户删除newuser，否则连接会断开
            if (let Some(password) <- TestUtils.getPassword()) {
                let result = client.auth(password)
            } else {
                throw Exception("No password if provided")
            }

            println("ACL DELUSER")
            let result = client.aclDelUser(user)
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
        } finally {
            try {
                println("ACL SAVE")
                let result = client.aclSave()
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }

    /**
     * 测试ACL SAVE命令
     *
     * 前提条件：需要使用ACL配置文件启动Redis服务端
     */
    @TestCase
    public func testAclSave() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL SAVE")
            let result = client.aclSave()
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    /**
     * 测试ACL LOAD命令
     *
     * 前提条件：需要使用ACL配置文件启动Redis服务端
     */
    @TestCase
    public func testAclLoad() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL LOAD")
            let result = client.aclLoad()
            println(result)

            println("ACL GETUSER ${user}")
            var getUserResult = client.aclGetUser(user)
            if (let Some(getUserResult) <- getUserResult) {
                for ((k, v) in getUserResult) {
                    if (let Some(v) <- v as ToString) {
                        println("${k} => ${v}")
                    }
                }
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
