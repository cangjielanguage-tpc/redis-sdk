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

internal import std.sync.AtomicBool
internal import std.sync.AtomicUInt64
internal import std.sync.AtomicOptionReference

public class RedisSetGetTask {
    static let totalInvokeCount = AtomicInt64(0)

    static let requestIdGenerator = AtomicInt64(300)

    private static let indexGenerator = AtomicUInt64(0)

    static let stopTime = AtomicInt64(0)

    static let running = AtomicBool(true)

    private let redisClients: Array<RedisClient>

    private let totalRequestCount: Int64

    private let executeNum: Int64

    private let barrier: Barrier

    public init(redisClients: Array<RedisClient>, totalRequestCount: Int64, executeNum: Int64, barrier: Barrier) {
        this.redisClients = redisClients
        this.totalRequestCount = totalRequestCount
        this.executeNum = executeNum
        this.barrier = barrier
    }

    public func run() {
        // 等待所有线程一起执行
        barrier.wait()

        var i = 0
        while (running.load() && (executeNum == -1 || i < executeNum)) {
            if (totalInvokeCount.load() >= totalRequestCount) {
                break;
            }

            // 发送消息，并收取对应的响应
            let id = requestIdGenerator.fetchAdd(1)
            let key = "foo${id}"
            let value = "bar${i}"
            try {
                let redisClient = redisClients[nextIndex()]
                redisClient.set(key, value)
                let result = redisClient.get(key)
                if (result != value) {
                    throw Exception("Expert ${value}, but got ${result}")
                }

                if (stopTime.load() == 0) {
                    let totalCount = totalInvokeCount.fetchAdd(2)
                    if (totalCount + 2 >= totalRequestCount) {
                        // 设置停止时间
                        stopTime.compareAndSwap(0, DateTime.now().toUnixTimeStamp().toMilliseconds());
                    }
                }

                i = i + 2
            } catch (ex: Exception) {
                ex.printStackTrace()
                break
            }
        }
    }

    @OverflowWrapping
    private func nextIndex(): Int64 {
        let index = indexGenerator.fetchAdd(1) % UInt64(redisClients.size)
        return Int64(index)
    }
}
