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
from std import sync.Barrier
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.*

//  最大循环次数
let maxLoopCount = 100

main(): Unit {
    let redisClient = RedisClientBuilder.builder().host("127.0.0.1").port(6379).password("mypassword").respVersion(3).
        readTimeout(Duration.second * 60).writeTimeout(Duration.second * 30).receiveBufferSize(32768).sendBufferSize(
        32768).build()

    //设置Main线程线程名
    Thread.currentThread.name = "MainThread"

    //线程1，调用redis key名称
    let thread1Key = "Thread1-Key"
    //线程2，调用redis key名称
    let thread2Key = "Thread2-Key"
    //Main线程，调用redis key名称
    let mainThreadKey = "MainThread-Key"

    //当调用3次wait后，阻塞的线程一起执行
    let barrier = Barrier(3)
    let fut1 = spawn {
        //线程1到达阻塞点
        barrier.wait()
        for (i in 0..maxLoopCount) {
            println("${Thread.currentThread.name}  : SET ${thread1Key}${i} Thread1-Value${i}")
            redisClient.set("${thread1Key}${i}", "Thread1-Value${i}")
            let res = redisClient.get("${thread1Key}${i}")
            println("${Thread.currentThread.name}  : GET ${thread1Key}${i} = ${res}")
            if (res.getOrThrow() != "Thread1-Value${i}") {
                throw RedisException("${Thread.currentThread.name} expected Thread1-Value${i} but ${res}")
            }
        }
        println("${Thread.currentThread.name} Success")
    }
    //设置线程1线程名
    fut1.thread.name = "Thread1"

    let fut2 = spawn {
        //线程2到达阻塞点
        barrier.wait()
        for (i in 0..maxLoopCount) {
            println("${Thread.currentThread.name} : SET ${thread2Key}${i} Thread2-Value${i}")
            redisClient.set("${thread2Key}${i}", "Thread2-Value${i}")
            let res = redisClient.get("${thread2Key}${i}")
            println("${Thread.currentThread.name} : GET ${thread2Key}${i} = ${res}")
            if (res.getOrThrow() != "Thread2-Value${i}") {
                throw RedisException("${Thread.currentThread.name} expected Thread2-Value${i} but ${res}")
            }
        }
        println("${Thread.currentThread.name} Success")
    }
    //设置线程2线程名
    fut2.thread.name = "Thread2"

    //main线程到达阻塞点
    barrier.wait()
    for (i in 0..maxLoopCount) {
        println("${Thread.currentThread.name} : SET ${mainThreadKey}${i} MainThread-Value${i}")
        redisClient.set("${mainThreadKey}${i}", "MainThread-Value${i}")
        let res = redisClient.get("${mainThreadKey}${i}")
        println("${Thread.currentThread.name} : GET ${mainThreadKey}${i} = ${res}")
        if (res.getOrThrow() != "MainThread-Value${i}") {
            throw RedisException("${Thread.currentThread.name} expected MainThread-Value${i} but ${res}")
        }
    }

    //阻塞等待线程1 2结束
    fut1.get()
    fut2.get()
}
