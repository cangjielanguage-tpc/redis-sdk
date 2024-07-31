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

package sentinel_example

import std.collection.HashMap
import redis_sdk.client.*

main(): Unit {

    let masterName = "mymaster"
    let redisClient = SentinelRedisClientBuilder
        // 哨兵监控的主从集群的名称
        .builder(masterName)
        // master实例的认证密码
        .masterPassword("mypassword")
        // 添加哨兵实例地址
        .addSentinelHostAndPort("127.0.0.1", 26379)
        .addSentinelHostAndPort("127.0.0.1", 26380)
        .addSentinelHostAndPort("127.0.0.1", 26381)
        .build()

    println("ping")
    let pong = redisClient.ping()
    println("reply: ${pong}")

    let key1 = "redis_example_test_key1"
    let value1 = "redis_example_test_value1"
    println("SET ${key1} ${value1}")
    let status = redisClient.set(key1, value1)
    println(status)

    println("GET ${key1}")
    let result = redisClient.get(key1)
    println(result)
}
