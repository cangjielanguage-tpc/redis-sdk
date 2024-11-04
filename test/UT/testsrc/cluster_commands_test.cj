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
public class ClusterCommandsTest {
    private var clusterConfig: ?ClusterRedisClientConfig = None
    private var redisClient: ?RedisClient = None<RedisClient>
    private var operateHostAndPort: ?HostAndPort = None
    private var forgetOperateNodeId: ?String = None
    private let mutex = ReentrantMutex()

    @BeforeAll
    protected func beforeAll(): Unit {
        if (let Some(config) <- (TestUtils.getRedisClientConfig() as ClusterRedisClientConfig)) {
            this.clusterConfig = config
            let localRedisClient = TestUtils.getRedisClient()

            var hostandports = ArrayList<HostAndPort>()
            for (hostandport in config.getClusterHostAndPorts()) {
                hostandports.append(hostandport)
            }
            var otherClients = ArrayList<RedisClient>()
            for (item in hostandports) {
                let redisClientConfig = RedisClientConfig()
                config.cloneTo(redisClientConfig)
                redisClientConfig.host = item.host
                redisClientConfig.port = item.port
                var client = RedisClientBuilder.builder(redisClientConfig).build()
                var role: ReplicationRole = client.role()
                if (role.getRoleName() == "slave") {
                    synchronized(mutex) {
                        if (forgetOperateNodeId.isNone()) {
                            this.operateHostAndPort = item
                            this.redisClient = client
                            forgetOperateNodeId = client.clusterMyId()
                        } else {
                            otherClients.append(client)
                        }
                    }
                } else {
                    otherClients.append(client)
                }
            }
            this.redisClient.getOrThrow().clusterReset(ClusterResetType.HARD)
            for (otherClient in otherClients) {
                otherClient.clusterForget(forgetOperateNodeId.getOrThrow())
            }
        }
    }

    @AfterAll
    protected func afterAll(): Unit {
        if (clusterConfig.isNone()) {
            return
        }

        let redisClient = redisClient.getOrThrow()
        let clusterConfig = clusterConfig.getOrThrow()
        var hostandports = ArrayList<HostAndPort>()
        for (hostandport in clusterConfig.getClusterHostAndPorts()) {
            hostandports.append(hostandport)
        }

        let operateHostAndPort = operateHostAndPort.getOrThrow()

        for (item in hostandports) {
            if (item != operateHostAndPort) {
                let redisClientConfig = RedisClientConfig()
                clusterConfig.cloneTo(redisClientConfig)
                redisClientConfig.host = item.host
                redisClientConfig.port = item.port
                var masterClient = RedisClientBuilder.builder(redisClientConfig).build()
                var role: ReplicationRole = masterClient.role()
                if ("master" == role.getRoleName()) {
                    redisClient.clusterReset(ClusterResetType.HARD)
                    masterClient.clusterMeet(operateHostAndPort.host, Int64(operateHostAndPort.port))
                    sleep(Duration.second * 5)
                    var m_nodeId = masterClient.clusterMyId().getOrThrow()
                    redisClient.clusterReplicate(m_nodeId)
                    sleep(Duration.second * 5)
                    return
                }
            }
        }
    }

    @TestCase
    public func testAddAndDelSlotsRange() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTSRANGE 100 105")
            var res = redisClient.clusterAddSlotsRange(100, 105)
            println(res)
            @Assert("OK",res)

            println("CLUSTER NODES")
            res = redisClient.clusterNodes()
            println(res)
            @Assert(res.contains("connected 100-105"))

            println("CLUSTER ADDSLOTSRANGE 110 120")
            res = redisClient.clusterAddSlotsRange(110, 120)
            println(res)
            @Assert("OK",res)

            println("CLUSTER NODES")
            res = redisClient.clusterNodes()
            println(res)
            @Assert(res.contains("connected 100-105 110-120"))

            println("CLUSTER DELSLOTSRANGE 100 105")
            res = redisClient.clusterDelSlotsRange(100, 105)
            println(res)
            @Assert("OK",res)

            println("CLUSTER NODES")
            res = redisClient.clusterNodes()
            println(res)
            @Assert(res.contains("connected 110-120"))

            println("CLUSTER DELSLOTSRANGE 100 105")
            res = redisClient.clusterDelSlotsRange(110, 120)
            println(res)
            @Assert("OK",res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterAddSlotsAndDelSlots() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTS 1 2 3 4 5")
            var res = redisClient.clusterAddSlots(1, 2, 3, 4, 5)
            println(res)
            @Assert("OK",res)

            println("CLUSTER NODES")
            res = redisClient.clusterNodes()
            println(res)
            @Assert(res.contains("connected 1-5"))

            println("CLUSTER DELSLOTS 1 2 3 4 5")
            res = redisClient.clusterDelSlots(1, 2, 3, 4, 5)
            println(res)
            @Assert("OK",res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterBumpEpoch() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER BUMPEPOCH")
            var res = redisClient.clusterBumpEpoch()
            println(res)

            let regex1 = Regex("^BUMPED [0-9]+$")
            let regex2 = Regex("^STILL [0-9]+$")
            match (regex1.matches(res)) {
                case Some(v) => @Assert(true)
                case None => match (regex2.matches(res)) {
                    case Some(v) => @Assert(true)
                    case None => @Assert(false)
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterMyId() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER MYID")
            var res = redisClient.clusterMyId()
            if (let Some(res) <- res) {
                println(res)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterCountFailureReports() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER MYID")
            var id = redisClient.clusterMyId().getOrThrow()
            println(id)

            println("CLUSTER COUNTFAILUREREPORTS ${id}")
            var res = redisClient.clusterCountFailureReports(id)
            println(res)
            @Assert(0,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterGetKeysInSlot() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTS 500")
            var res = redisClient.clusterAddSlots(500)
            println(res)

            println("CLUSTER GETKEYSINSLOT 500 1")
            var keys = redisClient.clusterGetKeysInSlot(500, 1)
            println(res)
            @Assert(keys.isEmpty())

            println("CLUSTER DELSLOTS 500")
            res = redisClient.clusterDelSlots(500)
            println(res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterInfo() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER INFO")
            let info = redisClient.clusterInfo()
            println(info)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterLinks() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER LINKS")
            let links = redisClient.clusterLinks()
            @Assert(0,links.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterMyShardId() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER MYSHARDID")
            let id = redisClient.clusterMyShardId()
            println(id)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterNodes() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER CLUSTERNODES")
            let nodes = redisClient.clusterNodes()
            println(nodes)
            @Assert(nodes.split("\n").size > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterSetSlotImporting() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTS 5100")
            var res = redisClient.clusterAddSlots(5100)
            println(res)

            println("CLUSTER CLUSTERNODES")
            let nodes = redisClient.clusterNodes().split("\n")
            println(nodes)

            let nodeId = nodes[0].split(" ")[0]

            println("CLUSTER SETSLOT 6000 IMPORTING ${nodeId}")
            let status = redisClient.clusterSetSlotImporting(6000, nodeId)
            println(status)
            @Assert("OK",status)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterSetSlotMigrating() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTS 5000")
            var res = redisClient.clusterAddSlots(5000)
            println(res)

            println("CLUSTER CLUSTERNODES")
            let nodes = redisClient.clusterNodes().split("\n")
            println(nodes)

            let nodeId = nodes[0].split(" ")[0]

            println("CLUSTER SETSLOT 60000 MIGRATING ${nodeId}")
            let status = redisClient.clusterSetSlotMigrating(5000, nodeId)
            println(status)
            @Assert("OK",status)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterSetSlotNode() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER CLUSTERNODES")
            let nodes = redisClient.clusterNodes().split("\n")
            println(nodes)

            let nodeId = nodes[0].split(" ")[0]

            println("CLUSTER SETSLOT 10000 NODE ${nodeId}")
            let status = redisClient.clusterSetSlotNode(10000, nodeId)
            println(status)
            @Assert("OK",status)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterShards() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }

        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER ADDSLOTS 3100 3101 3102 3105")
            var res = redisClient.clusterAddSlots(3100, 3101, 3102, 3105)
            println(res)
            @Assert("OK",res)

            println("CLUSTER SHARDS")
            let shards = redisClient.clusterShards()
            println(shards)
            @Assert(shards.size > 0)

            for (shardInfo in shards) {
                @Assert(shardInfo.getSlots().size > 1)

                for (slotRange in shardInfo.getSlots()) {
                    @Assert(2,slotRange.size)
                }

                @Assert(shardInfo.getNodes().size >= 1)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testClusterEpoch() {
        if (clusterConfig.isNone()) {
            @Assert(true)
            return
        }
        let redisClient = redisClient.getOrThrow()
        try {
            println("CLUSTER SETCONFIGEPOCH 1")
            var res = redisClient.clusterSetConfigEpoch(1)
            @Assert("OK",res)
        } catch (ex: Exception) {
            if (ex.message.startsWith("ERR Node config epoch is already non-zero")) {
                @Assert(true)
            } else {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }
}
