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
public class AclCommandsTest {
    private var redisClient: ?RedisClient = None<RedisClient>
    private let user = "new_acl_user1"
    private let password = "new_acl_pasword"

    @BeforeAll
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

    @AfterAll
    protected func afterAll(): Unit {
        let client = redisClient.getOrThrow()
        try {
            // 切换为default用户删除newuser，否则连接会断开
            if (let Some(password) <- TestUtils.getPassword()) {
                let result = client.auth(password)
            }
            println("ACL DELUSER")
            let result = client.aclDelUser(user)
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
        }
    }

    @TestCase
    public func testAclWhoAmI() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL WHOAMI")
            var who = client.aclWhoAmI()
            println(who)

            println("AUTH ${user} ********")
            let result = client.auth(user, password)
            println(result)

            println("ACL WHOAMI")
            who = client.aclWhoAmI()
            println(who)
            @Assert(who, user)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                // 切换为default用户
                if (let Some(password) <- TestUtils.getPassword()) {
                    let result = client.auth(password)
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testAclGenpass() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL GENPASS")
            var pass = client.aclGenPass()
            println(pass)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclGenpassWithBis() {
        let client = redisClient.getOrThrow()
        let bitsSize = 128
        try {
            println("ACL GENPASS ${bitsSize}")
            var pass = client.aclGenPass(bitsSize)
            println(pass)

            @Assert(pass.size, bitsSize / 4)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclList() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL LIST")
            var result = client.aclList()
            for (entry in result) {
                println(entry)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclUsers() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL USERS")
            var result = client.aclUsers()
            for (user in result) {
                println(user)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclSetUser() {
        let client = redisClient.getOrThrow()
        let user = "new_acl_user2"
        try {
            println("ACL GETUSER ${user}")
            var getUserResult = client.aclGetUser(user)
            if (let Some(getUserResult) <- getUserResult) {
                @Assert(false)
            } else {
                @Assert(true)
            }

            println("ACL SETUSER ${user}")
            var result = client.aclSetUser(user)
            println(result)

            println("ACL GETUSER ${user}")
            getUserResult = client.aclGetUser(user)
            if (let Some(getUserResult) <- getUserResult) {
                for ((k, v) in getUserResult) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                println("ACL DELUSER ${user}")
                let result = client.aclDelUser(user)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }

    @TestCase
    public func testAclSetUserWithRules() {
        let client = redisClient.getOrThrow()
        let user = "new_acl_user3"
        try {
            println("ACL SETUSER ${user} allkeys on +@string +@set -SADD >${password}")
            let setUserResult = client.aclSetUser(user, "allkeys", "on", "+@string", "+@set", "-SADD", ">${password}")
            println(setUserResult)

            println("ACL GETUSER ${user}")
            let getUserResult = client.aclGetUser(user)
            if (let Some(getUserResult) <- getUserResult) {
                for ((k, v) in getUserResult) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                println("ACL DELUSER ${user}")
                let result = client.aclDelUser(user)
                println(result)
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }

    @TestCase
    public func testAclCat() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL CAT")
            let categories = client.aclCat()
            println(categories)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclCatWithCategory() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL CAT hash")
            let categories = client.aclCat("hash")
            println(categories)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAcllog() {
        let client = redisClient.getOrThrow()
        try {
            try {
                println("AUTH wrong_user1 wrong_password1")
                let result = client.auth("wrong_user1", "wrong_password1")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            try {
                println("AUTH wrong_user2 wrong_password2")
                let result = client.auth("wrong_user2", "wrong_password2")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            println("ACL LOG")
            let logEntries = client.aclLog()
            for (logEntry in logEntries) {
                for ((k, v) in logEntry) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                println("ACL LOG RESET")
                let result = client.aclLogReset()
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }
        }
    }

    @TestCase
    public func testAcllogWithLimit() {
        let client = redisClient.getOrThrow()
        try {
            try {
                println("AUTH wrong_user1 wrong_password1")
                let result = client.auth("wrong_user1", "wrong_password1")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            try {
                println("AUTH wrong_user2 wrong_password2")
                let result = client.auth("wrong_user2", "wrong_password2")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            println("ACL LOG 1")
            let logEntries = client.aclLog(1)
            @Assert(logEntries.size, 1)
            for (logEntry in logEntries) {
                for ((k, v) in logEntry) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAcllogReset() {
        let client = redisClient.getOrThrow()
        try {
            try {
                println("AUTH wrong_user1 wrong_password1")
                let result = client.auth("wrong_user1", "wrong_password1")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            println("ACL LOG RESET")
            let result = client.aclLogReset()
            println(result)

            println("ACL LOG")
            let logEntries = client.aclLog()
            @Assert(logEntries.isEmpty())
            for (logEntry in logEntries) {
                for ((k, v) in logEntry) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclLoad() {
        let client = redisClient.getOrThrow()
        try {
            try {
                println("AUTH wrong_user1 wrong_password1")
                let result = client.auth("wrong_user1", "wrong_password1")
                println(result)
            } catch (ex: Exception) {
                println(ex.message)
            }

            println("ACL LOG RESET")
            let result = client.aclLogReset()
            println(result)

            println("ACL LOG")
            let logEntries = client.aclLog()
            @Assert(logEntries.isEmpty())
            for (logEntry in logEntries) {
                for ((k, v) in logEntry) {
                    if (let Some(v) <- (v as ToString)) {
                        println("${k} => ${v}")
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclDryRun() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL DRYRUN default SET acl_dryrun_key1 acl_dryrun_key2")
            let result = client.aclDryRun("default", "SET", "NX", "acl_dryrun_key1", "acl_dryrun_key2")
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testAclDryRunRedisCommand() {
        let client = redisClient.getOrThrow()
        try {
            println("ACL DRYRUN default SET acl_dryrun_key1 acl_dryrun_key2")
            let redisCommand = RedisCommandBuilder.set("acl_dryrun_key1", "acl_dryrun_key2", SetParams().nx())
            let result = client.aclDryRun("default", redisCommand)
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
