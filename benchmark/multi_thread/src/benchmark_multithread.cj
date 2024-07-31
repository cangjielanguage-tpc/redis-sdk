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

package multi_thread

internal import std.argopt.ArgOpt
internal import std.collection.ArrayList
internal import std.convert.Parsable
internal import std.format.Formatter
internal import std.os.getArgs
internal import std.runtime.GC
internal import std.sync.sleep
internal import std.sync.AtomicInt64
internal import std.sync.Barrier
internal import std.time.DateTime
internal import std.time.Duration
internal import std.time.DurationExtension
internal import hyperion.logadapter.*
internal import redis_sdk.client.api.*
internal import redis_sdk.client.*

let DEFAULT_HOST = "127.0.0.1"
let DEFAULT_PORT: UInt16 = 6379
let DEFAULT_THRED_COUNT = 100
let DEFAULT_TOTAL_REQUEST_COUNT = 10000000

let HOST_ARG = "--host"
let PORT_ARG = "--port"
let PASSSWORD_ARG = "--password"
let MAX_CONNECTSION_ARG = "--maxConnections"
let THREAD_COUNT_ARG = "--threadCount"
let TOTAL_REQUEST_COUNT = "--totalRequestCount"
let LONG_ARG_LIST: Array<String> = Array<String>(
    ["host=", "port=", "password=", "maxConnections=", "threadCount=", "totalRequestCount="])

main() {
    // LoggerFactory.setLevel(LogLevel.TRACE)
    println(
        "Usage: multi_thread/build/release/bin/main --host=127.0.0.1 --port=6379 --password=******** --maxConnections=3 --threadCount=100 --totalRequestCount=10000000"
    )
    let args = getArgs()
    if (args.size > 0) {
        println("Command line args: ${args}")
    }

    println("Start BenchMarkClient")
    let argOpt = ArgOpt(args, "", LONG_ARG_LIST)

    var host = DEFAULT_HOST
    var port = DEFAULT_PORT
    var maxConnections = 1
    var password: ?String = None
    var threadCount = DEFAULT_THRED_COUNT
    var totalRequestCount = DEFAULT_TOTAL_REQUEST_COUNT
    if (let Some(argHost) <- argOpt.getArg(HOST_ARG)) {
        host = argHost
    }

    if (let Some(argPort) <- argOpt.getArg(PORT_ARG)) {
        port = UInt16.parse(argPort)
    }

    if (let Some(argMaxConnections) <- argOpt.getArg(MAX_CONNECTSION_ARG)) {
        maxConnections = Int64.parse(argMaxConnections)
    }

    if (let Some(argPassword) <- argOpt.getArg(PASSSWORD_ARG)) {
        password = argPassword
    }

    if (let Some(argThreadCount) <- argOpt.getArg(THREAD_COUNT_ARG)) {
        threadCount = Int64.parse(argThreadCount)
    }

    if (let Some(argTotalRequestCount) <- argOpt.getArg(TOTAL_REQUEST_COUNT)) {
        totalRequestCount = Int64.parse(argTotalRequestCount)
    }

    println("Redis Server: ${host}:${port}")
    println("Max connections: ${maxConnections}")
    if (let Some(password) <- password) {
        println("Password: ********")
    }
    println("Thread count: ${threadCount}")
    println("Total request count: ${totalRequestCount}")

    let clientConfig = RedisClientConfig()
    clientConfig.host = host
    clientConfig.port = port

    // 是否开启每个连接一个写线程
    clientConfig.asyncWrite = true
    // 通过切片方式减少数组拷贝
    clientConfig.sliceExceedBuffer = true
    // 是否允许借出的连接被多个线程同时使用
    clientConfig.useNonExclusiveObjectPool = true
    // 是否将ByteBuffer池化重用
    clientConfig.usePooledBufferAllocator = true

    if (let Some(password) <- password) {
        clientConfig.password = password.toArray()
    }

    //redis客户端初始化
    let redisClients = getRedisClients(clientConfig, maxConnections)

    for (i in 0..redisClients.size) {
        let key = "fooKey${i}"
        let value = "barValue${i}"
        try {
            println("SET ${key} ${value}")
            let status = redisClients[i].set(key, value)
            println(status)
            println("GET ${key}")
            let result = redisClients[i].get(key)
            println(result)
        } catch (ex: Exception) {
            ex.printStackTrace()
            throw ex
        }
    }

    let barrier = Barrier(threadCount + 1)
    var executeNum = totalRequestCount / threadCount
    if (totalRequestCount % threadCount > 0) {
        executeNum = executeNum + 1
    }
    let loopCount = executeNum
    let finalTotalRequestCount = totalRequestCount
    // 启动压测线程
    for (i in 1..=threadCount) {
        spawn {
             =>
            let task = RedisSetGetTask(redisClients, finalTotalRequestCount, loopCount, barrier)
            task.run()
        }
    }

    // statistic tps
    var startTime = DateTime.now()
    barrier.wait()
    let startDateFromat = formatDateTime(startTime);
    println("${startDateFromat}, start bench mark");

    var lastCount = 0
    while (true) {
        sleep(Duration.second * 10);
        if (RedisSetGetTask.stopTime.load() != 0) {
            break;
        }

        let currentCount = RedisSetGetTask.totalInvokeCount.load()
        let now = DateTime.now()
        let formatDate = formatDateTime(now)
        let delatCount = currentCount - lastCount
        let tps = currentCount * 1000 / (now.toUnixTimeStamp().toMilliseconds() -
            startTime.toUnixTimeStamp().toMilliseconds());
        lastCount = currentCount
        println("${formatDate}, total count: ${currentCount}, tps: ${tps}")

        if (totalRequestCount != -1 && (currentCount >= totalRequestCount)) {
            if (RedisSetGetTask.running.load()) {
                RedisSetGetTask.running.compareAndSwap(true, false)
            }
        }

        if (delatCount <= 0) {
            break;
        }
    }

    let endTimeMills = RedisSetGetTask.stopTime.load()
    let endDateTime = DateTime.fromUnixTimeStamp(Duration.millisecond * endTimeMills)
    let endDateFromat = formatDateTime(endDateTime);
    let totalCount = RedisSetGetTask.totalInvokeCount.load()
    let totalTps = totalCount * 1000 / (endTimeMills - startTime.toUnixTimeStamp().toMilliseconds());
    println("${endDateFromat}, total count: ${totalCount}  final tps: ${totalTps}.")

    println("Stop BenchMarkClient")
    // GC后打HeapDump，查看是否有内存泄露
    GC(heavy: false)

    sleep(Duration.minute * 5)
}

/**
 * 创建多个RedisClient
 */
func getRedisClients(clientConfig: RedisClientConfig, count: Int64): Array<RedisClient> {
    let clients = ArrayList<RedisClient>()
    for (i in 0..count) {
        let redisClientBuilder = RedisClientBuilder.builder(clientConfig)
        let redisClient = redisClientBuilder.build()
        println("Created ${i + 1} client")
        clients.append(redisClient)
    }
    return clients.toArray()
}

func formatDateTime(dateTime: DateTime): String {
    let year = dateTime.year
    let month = dateTime.monthValue
    let day = dateTime.dayOfMonth
    let hour = dateTime.hour
    let minute = dateTime.minute
    let second = dateTime.second
    let millSecond = dateTime.nanosecond / (1000 * 1000)

    return year.format("04") + "-" + month.format("02") + "-" + day.format("02") + "-" + hour.format("02") + ":" +
        minute.format("02") + ":" + second.format("02") + "." + millSecond.format("03")
}
