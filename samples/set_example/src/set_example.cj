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

from std import time.Duration
from std import time.DurationExtension
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.*

main() {
    let redisClient = RedisClientBuilder.builder().host("127.0.0.1").port(6379).password("mypassword").respVersion(3).
        readTimeout(Duration.second * 60).writeTimeout(Duration.second * 30).receiveBufferSize(32768).sendBufferSize(
        32768).build()

    let key1 = "redisExampleTestSetKey1"
    let value1 = "redisExampleTestSetValue1"
    let value2 = "redisExampleTestSetValue2"
    let value3 = "redisExampleTestSetValue3"

    println("SADD ${key1} ${value1} ${value2} ${value3}")
    var count = redisClient.sadd(key1, value1, value2, value3)
    println(count)

    println("SMEMBERS ${key1}")
    var elements = redisClient.smembers(key1)
    println(elements)

    println("SPOP ${key1}")
    var element = redisClient.spop(key1)
    println(element.getOrThrow())

    println("SPOP ${key1}")
    elements = redisClient.spop(key1, 2)
    println(elements)

    println("SMEMBERS ${key1}")
    elements = redisClient.smembers(key1)
    println(elements)
}
