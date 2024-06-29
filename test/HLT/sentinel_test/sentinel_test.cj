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
from std import sync.*
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.RedisClient
from redis_sdk import redis.client.RedisClientBuilder
from redis_sdk import redis.client.RedisSubscriberBuilder

// 哨兵节点
let sentinel = HostAndPort("127.0.0.1", 26379)
// 集群名称
let MASTER_NAME = "mymaster"

/**
 * 哨兵模式特殊命令测试
 * 测试要求.至少搭建一个 一主两从 三哨兵的集群
 * 配置上述的sentinel为其中一个哨兵节点
 * 配置集群主节点名称 MASTER_NAME
 */
@Test
public class SentinelCommandTests {
    private var redisClient = RedisClientBuilder.buildRedisClient(sentinel.host, sentinel.port)

    private let subscriber = RedisSubscriberBuilder.builder().host(sentinel.host).port(sentinel.port).build()

    protected func beforeAll(): Unit {
    }

    protected func afterAll(): Unit {
    }

    /**
     * 测试强制故障转移命令,执行failover命令后,集群主节点会切换
     */
    @TestCase
    public func sentinelFailover() {
        try {
            println("SENTINEL GET-MASTER-ADDR-BY-NAME ${MASTER_NAME}")
            let (host, port) = redisClient.sentinelGetMasterAddrByName(MASTER_NAME).getOrThrow()
            println("(${host},${port})")
            let oldMaster = HostAndPort(host, UInt16.parse(port))

            let nweMasterBuilder = AtomicReference<StringBuilder>(StringBuilder())
            subscriber.setSubscriberListener(SentinelFailoverListener(nweMasterBuilder, redisClient, subscriber))
            subscriber.blockPsubscribe("*")

            let chunks = nweMasterBuilder.load().toString().split(" ")
            @Assert(oldMaster != HostAndPort(chunks[3], UInt16.parse(chunks[4])))

            println("SENTINEL GET-MASTER-ADDR-BY-NAME ${MASTER_NAME}")
            let (host1, port1) = redisClient.sentinelGetMasterAddrByName(MASTER_NAME).getOrThrow()
            println("(${host1},${port1})")
            @Assert(oldMaster != HostAndPort(host1, UInt16.parse(port1)))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    /**
     * 测试Remove和Monitor命令,将主节点从哨兵监控中移除.和添加主节点
     */
    @TestCase
    public func sentinelRemoveAndMonitor() {
        try {
            println("SENTINEL GET-MASTER-ADDR-BY-NAME ${MASTER_NAME}")
            let (host, port) = redisClient.sentinelGetMasterAddrByName(MASTER_NAME).getOrThrow()
            println("(${host},${port})")

            println("SENTINEL REMOVE ${MASTER_NAME}")
            var res = redisClient.sentinelRemove(MASTER_NAME)
            println(res)
            @Assert("OK",res)

            try {
                println("SENTINEL REMOVE ${MASTER_NAME}")
                var res = redisClient.sentinelRemove(MASTER_NAME)
                println(res)
                @Assert(false)
            } catch (ex: RedisException) {
            }

            println("SENTINEL MONITOR ${MASTER_NAME} ${host} ${port} 2")
            res = redisClient.sentinelMonitor(MASTER_NAME, host, Int64.parse(port), 2)
            println(res)
            @Assert("OK",res)

            try {
                println("SENTINEL MONITOR ${MASTER_NAME} ${host} ${port} 2")
                res = redisClient.sentinelMonitor(MASTER_NAME, host, Int64.parse(port), 2)
                println(res)
                @Assert(false)
            } catch (ex: RedisException) {
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}

public class SentinelFailoverListener <: SubscriberAwareListener {
    private let newMaster: AtomicReference<StringBuilder>

    private let redisClient: RedisClient

    public init(newMaster: AtomicReference<StringBuilder>, redisClient: RedisClient, subscriber: Subscriber) {
        super(subscriber)
        this.newMaster = newMaster
        this.redisClient = redisClient
    }

    public func onMessage(channel: String, message: String): Unit {
    }

    public func onPMessage(pattern: String, channel: String, message: String): Unit {
        if (channel == "+switch-master") {
            newMaster.store(StringBuilder(message))
            punsubscribe()
        } else if (channel == "-failover-abort") {
            punsubscribe()
            throw RedisException(
                "Unfortunately sentinel cannot failover... reason(channel) : ${channel} / message : ${message}")
        }
    }

    public func onSubscribe(channel: String, subscribedChannels: Int64): Unit {
    }

    public func onUnsubscribe(channel: String, subscribedChannels: Int64): Unit {
    }

    public func onPSubscribe(pattern: String, subscribedChannels: Int64): Unit {
        redisClient.sentinelFailover(MASTER_NAME)
    }

    public func onPUnsubscribe(pattern: String, subscribedChannels: Int64): Unit {
    }

    public func onPong(message: String): Unit {
    }

    public func onExceptionCaught(ex: Exception): Unit {
    }
}
