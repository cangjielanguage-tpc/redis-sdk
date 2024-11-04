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
public class StreamCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testXack() {
        let STREAM_NAME = "xack-stream"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xack-group"
        let MY_CONSUMER = "xack-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var res = client.xadd(STREAM_NAME, map)
            println(res)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0")
            var res1 = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res1)

            let streamQeury1 = HashMap<String, StreamEntryID>()
            streamQeury1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var range = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1).block(1), streamQeury1)
            if (let Some(range) <- range) {
                for ((streamName, entitys) in range) {
                    print(streamName + ": ")
                    println(entitys)
                }
                @Assert(1,range.size)

                let (streamName, entitys) = range.get(0).getOrThrow()
                let id = entitys.get(0).getOrThrow().getId()

                println("XACK ${STREAM_NAME} ${G1} ${id}")
                var res2 = client.xack(STREAM_NAME, G1, id)
                println(res2)

                @Assert(1,res2)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXadd() {
        let S1 = "xadd-stream1"
        let S2 = "xadd-stream2"

        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "f3"
        let V3 = "v3"
        let F4 = "f4"
        let V4 = "v4"
        let F5 = "f5"
        let V5 = "v5"

        let client = redisClient.getOrThrow()
        try {
            client.del(S1)
            client.del(S2)

            try {
                println("XADD ${S1}")
                var res = client.xadd(S1, HashMap<String, String>())
                println(res)
                @Assert(false)
            } catch (ex: RedisException) {
                println("RedisException")
            }

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${S1} ${F1} ${V1}")
            var id1 = client.xadd(S1, map1)
            println(id1)
            if (let Some(id1) <- id1) {
            } else {
                @Assert(false)
            }

            let map2 = HashMap<String, String>()
            map1.put(F1, V1)
            map2.put(F2, V2)

            println("XADD ${S1} ${F1} ${V1} ${F2} ${V2}")
            var id2 = client.xadd(S1, map2)
            println(id2)

            @Assert(id2.getOrThrow() > id1.getOrThrow())

            let map3 = HashMap<String, String>()
            map3.put(F2, V2)
            map3.put(F3, V3)

            println("XADD ${S2} ${F2} ${V2} ${F3} ${V3}")
            var id3 = client.xadd(S2, map3)
            println(id3)

            let idIn = StreamEntryID(id3.getOrThrow().getTime() + 1, 1)
            println("XADD ${S2} ${idIn} ${F2} ${V2} ${F3} ${V3}")
            var id4 = client.xadd(S2, idIn, map3)
            println(id4)
            @Assert(idIn,id4)
            @Assert(id4.getOrThrow()>id3.getOrThrow())

            let map5 = HashMap<String, String>()
            map5.put(F4, V4)
            map5.put(F5, V5)
            println("XADD ${S2} ${F4} ${V4} ${F5} ${V5}")
            var id5 = client.xadd(S2, map5)
            println(id5)
            @Assert(id5.getOrThrow()>id4.getOrThrow())

            println("XADD ${S2} XAXLEN 3 ${F4} ${V4} ${F5} ${V5}")
            var id6 = client.xadd(S2, XAddParams().maxLen(3), map5)
            println(id6)
            @Assert(id6.getOrThrow()>id5.getOrThrow())

            println("XLEN ${S2}")
            var len = client.xlen(S2)
            println(len)
            @Assert(3,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(S1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
            try {
                client.del(S2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXaddWithParams() {
        let S1 = "xadd-stream1"
        let S2 = "xadd-stream2"
        let S3 = "xadd-stream3"

        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "f3"
        let V3 = "v3"
        let F4 = "f4"
        let V4 = "v4"
        let F5 = "f5"
        let V5 = "v5"

        let client = redisClient.getOrThrow()
        try {
            client.del(S1)
            client.del(S2)
            client.del(S3)

            try {
                println("XADD ${S1}")
                var res = client.xadd(S1, XAddParams(), HashMap<String, String>())
                println(res)
                @Assert(false)
            } catch (ex: RedisException) {
                println("RedisException")
            }

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${S1} * ${F1} ${V1}")
            var id1 = client.xadd(S1, map1)
            println(id1)
            if (let Some(id1) <- id1) {
            } else {
                @Assert(false)
            }

            let map2 = HashMap<String, String>()
            map1.put(F1, V1)
            map2.put(F2, V2)

            println("XADD ${S1} * ${F1} ${V1} ${F2} ${V2}")
            var id2 = client.xadd(S1, XAddParams(), map2)
            println(id2)

            @Assert(id2.getOrThrow() > id1.getOrThrow())

            let map3 = HashMap<String, String>()
            map3.put(F2, V2)
            map3.put(F3, V3)

            println("XADD ${S2} * ${F2} ${V2} ${F3} ${V3}")
            var id3 = client.xadd(S2, XAddParams(), map3)
            println(id3)

            let idIn = StreamEntryID(id3.getOrThrow().getTime() + 1, 1)
            println("XADD ${S2} ${idIn} ${F2} ${V2} ${F3} ${V3}")
            var id4 = client.xadd(S2, XAddParams().id(idIn), map3)
            println(id4)
            @Assert(idIn,id4)
            @Assert(id4.getOrThrow()>id3.getOrThrow())

            let map5 = HashMap<String, String>()
            map5.put(F4, V4)
            map5.put(F5, V5)
            println("XADD ${S2} ${F4} ${V4} ${F5} ${V5}")
            var id5 = client.xadd(S2, XAddParams(), map5)
            println(id5)
            @Assert(id5.getOrThrow()>id4.getOrThrow())

            println("XADD ${S2} XAXLEN ~ 3 ${F4} ${V4} ${F5} ${V5}")
            var id6 = client.xadd(S2, XAddParams().maxLen(3).exactTrimming(), map5)
            println(id6)
            @Assert(id6.getOrThrow()>id5.getOrThrow())

            println("XLEN ${S2}")
            var len = client.xlen(S2)
            println(len)
            @Assert(3,len)

            println("XADD ${S3} NOMKSTREAM XAXLEN ~ 3 ${F4} ${V4} ${F5} ${V5}")
            var id7 = client.xadd(S3, XAddParams().maxLen(3).exactTrimming().noMkStream(), map5)
            println(id7)

            if (let Some(id7) <- id7) {
                @Assert(false)
            }

            println("EXISTE ${S3}")
            var exists = client.exists(S3)
            println(exists)
            @Assert(false,exists)

            println("XADD ${S3} NOMKSTREAM MINID 2 2-* ${F4} ${V4} ${F5} ${V5}")
            id7 = client.xadd(S3, XAddParams().minId("2").id(2), map5)
            println(id7)

            println("XLEN ${S3}")
            len = client.xlen(S3)
            println(len)
            @Assert(1,len)

            println("XADD ${S3} NOMKSTREAM MINID 4 3-0 ${F4} ${V4} ${F5} ${V5}")
            id7 = client.xadd(S3, XAddParams().minId("4").id(3), map5)
            println(id7)

            println("XLEN ${S3}")
            len = client.xlen(S3)
            println(len)
            @Assert(0,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(S1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
            try {
                client.del(S2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
            try {
                client.del(S3)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXaddParamsId() {
        let S1 = "xadd-stream"

        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(S1)
            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${S1} 0-1 ${F1} ${V1}")
            var id = client.xadd(S1, XAddParams().id(0, 1), map)
            println(id)
            if (let Some(id) <- id) {
                @Assert("0-1",id.toString())
                @Assert(0,id.getTime())
                @Assert(1,id.getSequence())
            } else {
                @Assert(false)
            }

            println("XADD ${S1} 2-3 ${F1} ${V1}")
            id = client.xadd(S1, XAddParams().id(2, 3), map)
            println(id)
            if (let Some(id) <- id) {
                @Assert(2,id.getTime())
                @Assert(3,id.getSequence())
            } else {
                @Assert(false)
            }

            println("XADD ${S1} 4 ${F1} ${V1}")
            id = client.xadd(S1, XAddParams().id(4), map)
            println(id)
            if (let Some(id) <- id) {
                @Assert(4,id.getTime())
                @Assert(0,id.getSequence())
            } else {
                @Assert(false)
            }

            println("XADD ${S1} 5-6 ${F1} ${V1}")
            id = client.xadd(S1, XAddParams().id("5-6"), map)
            println(id)
            if (let Some(id) <- id) {
                @Assert(5,id.getTime())
                @Assert(6,id.getSequence())
            } else {
                @Assert(false)
            }

            println("XADD ${S1} * ${F1} ${V1}")
            id = client.xadd(S1, XAddParams(), map)
            println(id)
            if (let Some(id) <- id) {
            } else {
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(S1)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXinfo() {
        let STREAM_NAME = "xadd-stream1"
        let F1 = "f1"
        let V1 = "v1"
        let V2 = "v2"
        let G1 = "G1"
        let G2 = "G2"
        let MY_CONSUMER = "myConsumer"
        let MY_CONSUMER2 = "myConsumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map1)
            println(id1)

            map1.put(F1, V2)

            println("XADD ${STREAM_NAME} * ${F1} ${V2}")
            var id2 = client.xadd(STREAM_NAME, map1)
            println(id2)

            if (let Some(id1) <- id1) {
            } else {
                @Assert(false)
            }

            println("XINFO STREAM ${STREAM_NAME}")
            var streamInfo = client.xinfoStream(STREAM_NAME)
            println(streamInfo)

            if (let Some(id2) <- id2) {
            } else {
                @Assert(false)
            }

            println("XGROUP CREATE ${STREAM_NAME} ${G1} $")
            var res = client.xgroupCreate(STREAM_NAME, G1, StreamEntryID.LAST_ENTRY, false)
            println(res)

            let streamQeury11 = HashMap<String, StreamEntryID>()
            streamQeury11.put(STREAM_NAME, StreamEntryID("0-0"))

            println("XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 STREAMS ${STREAM_NAME} 0-0")
            var res1 = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1), streamQeury11)
            if (let Some(res1) <- res1) {
                for ((streamName, entitys) in res1) {
                    print(streamName + ": ")
                    println(entitys)
                }
            } else {
                println("None")
            }

            println("XINFO GROUPS ${STREAM_NAME}")
            var groupInfo = client.xinfoGroups(STREAM_NAME)
            println(groupInfo)

            println("XINFO CONSUMERS ${STREAM_NAME} ${G1}")
            var consumerInfo = client.xinfoConsumers(STREAM_NAME, G1)
            println(consumerInfo)

            @Assert(2,streamInfo.getLength())
            @Assert(1,streamInfo.getRadixTreeKeys())
            @Assert(2,streamInfo.getRadixTreeNodes())
            @Assert(0,streamInfo.getGroups())
            @Assert(V1,streamInfo.getFirstEntry().getFields().get(F1))
            @Assert(V2,streamInfo.getLastEntry().getFields().get(F1))
            @Assert(id2,streamInfo.getLastGeneratedId())

            @Assert(1,groupInfo.size)
            if (let Some(groupInfo) <- groupInfo.get(0)) {
                @Assert(G1,groupInfo.getName())
                @Assert(1,groupInfo.getConsumers())
                @Assert(0,groupInfo.getPending())
                @Assert(id2,groupInfo.getLastDeliveredId())
            } else {
                @Assert(false)
            }

            if (let Some(consumerInfo) <- consumerInfo.get(0)) {
                @Assert(MY_CONSUMER,consumerInfo.getName())
                @Assert(0,consumerInfo.getPending())
                @Assert(consumerInfo.getIdle() >= 0)
            } else {
                @Assert(false)
            }

            println("XGROUP CREATE ${STREAM_NAME} ${G2} $")
            res = client.xgroupCreate(STREAM_NAME, G2, StreamEntryID.LAST_ENTRY, false)
            println(res)

            println("XREADGROUP GROUP ${G1} ${MY_CONSUMER2} COUNT 1 STREAMS ${STREAM_NAME} 0-0")
            res1 = client.xreadGroup(G1, MY_CONSUMER2, XReadGroupParams().count(1), streamQeury11)
            if (let Some(res1) <- res1) {
                for ((streamName, entitys) in res1) {
                    print(streamName + ": ")
                    println(entitys)
                }
            } else {
                println("None")
            }

            println("XREADGROUP GROUP ${G2} ${MY_CONSUMER} COUNT 1 STREAMS ${STREAM_NAME} 0-0")
            res1 = client.xreadGroup(G2, MY_CONSUMER, XReadGroupParams().count(1), streamQeury11)
            if (let Some(res1) <- res1) {
                for ((streamName, entitys) in res1) {
                    print(streamName + ": ")
                    println(entitys)
                }
            } else {
                println("None")
            }

            println("XREADGROUP GROUP ${G2} ${MY_CONSUMER2} COUNT 1 STREAMS ${STREAM_NAME} 0-0")
            res1 = client.xreadGroup(G2, MY_CONSUMER2, XReadGroupParams().count(1), streamQeury11)
            if (let Some(res1) <- res1) {
                for ((streamName, entitys) in res1) {
                    print(streamName + ": ")
                    println(entitys)
                }
            } else {
                println("None")
            }

            println("XINFO GROUPS ${STREAM_NAME}")
            var manyGroupsInfo = client.xinfoGroups(STREAM_NAME)
            println(manyGroupsInfo)

            println("XINFO CONSUMERS ${STREAM_NAME} ${G2}")
            var manyConsumerInfo = client.xinfoConsumers(STREAM_NAME, G2)
            println(manyConsumerInfo)

            @Assert(2,manyGroupsInfo.size)
            @Assert(2,manyConsumerInfo.size)

            println("XINFO STREAM ${STREAM_NAME} FULL")
            var streamInfoFull = client.xinfoStreamFull(STREAM_NAME)
            println(streamInfoFull)

            @Assert(2,streamInfoFull.getEntries().size)
            @Assert(2,streamInfoFull.getGroups().size)
            @Assert(2,streamInfoFull.getLength())
            @Assert(1,streamInfoFull.getRadixTreeKeys())
            @Assert(2,streamInfoFull.getRadixTreeNodes())
            @Assert(0,streamInfo.getGroups())
            @Assert(G1,streamInfoFull.getGroups().get(0).getOrThrow().getName())
            @Assert(G2,streamInfoFull.getGroups().get(1).getOrThrow().getName())
            @Assert(V1,streamInfoFull.getEntries().get(0).getOrThrow().getFields().get(F1))
            @Assert(V2,streamInfoFull.getEntries().get(1).getOrThrow().getFields().get(F1))
            @Assert(id2,streamInfoFull.getLastGeneratedId())

            println("XINFO STREAM ${STREAM_NAME} FULL COUNT 10")
            streamInfoFull = client.xinfoStreamFull(STREAM_NAME, 10)
            println(streamInfoFull)

            @Assert(G1,streamInfoFull.getGroups().get(0).getOrThrow().getName())
            @Assert(G2,streamInfoFull.getGroups().get(1).getOrThrow().getName())
            @Assert(V1,streamInfoFull.getEntries().get(0).getOrThrow().getFields().get(F1))
            @Assert(V2,streamInfoFull.getEntries().get(1).getOrThrow().getFields().get(F1))
            @Assert(id2,streamInfoFull.getLastGeneratedId())

            try {
                println("XINFO STREAM random")
                streamInfo = client.xinfoStream("random")
                println(streamInfo)
                @Assert(false)
            } catch (ex: RedisException) {
                println("RedisException")
                @Assert(true)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXinfoStreamFullWithPending() {
        let STREAM_NAME = "streamfull2"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xreadGroup-group"
        let MY_CONSUMER = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * STREAMS ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)

            let streamQeury1 = HashMap<String, StreamEntryID>()
            streamQeury1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var range = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1), streamQeury1)
            if (let Some(range) <- range) {
                @Assert(1,range.size)
                for ((streamName, entitys) in range) {
                    print(streamName + ": ")
                    println(entitys)
                }
                if (let Some((stream, entities)) <- range.get(0)) {
                    @Assert(1,entities.size)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XINFO STREAM ${STREAM_NAME} FULL")
            var full = client.xinfoStreamFull(STREAM_NAME)
            println(full)

            @Assert(1,full.getGroups().size)
            var group = full.getGroups().get(0).getOrThrow()
            @Assert(G1,group.getName())

            @Assert(1,group.getPending().size)

            @Assert(1,group.getConsumers().size)
            var consumer = group.getConsumers().get(0).getOrThrow()
            @Assert(MY_CONSUMER,consumer.getName())
            @Assert(consumer.getSeenTime() >= 0)
            @Assert(1,consumer.getPending().size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXautoclaim() {
        let STREAM_NAME = "xpending-stream"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xpending-group"
        let MY_CONSUMER = "xpending-consumer"
        let MY_CONSUMER2 = "xpending-consumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0 ")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            let map1 = HashMap<String, StreamEntryID>()
            map1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var res1 = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1).block(1), map1)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ${MY_CONSUMER}")
            var pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3).consumer(MY_CONSUMER))
            println(pendingRange)

            sleep(100 * Duration.millisecond)

            println("XAUTOCLAIM ${STREAM_NAME} ${G1} ${MY_CONSUMER2} 50 0-0 COUNT 1")
            let (entryId, entrtys) = client.xautoclaim(
                STREAM_NAME,
                G1,
                MY_CONSUMER2,
                50,
                StreamEntryID(),
                XAutoClaimParams().count(1)
            )

            print(entryId.toString() + ": ")
            println(entrtys)
            @Assert(1,entrtys.size)
            @Assert(pendingRange.get(0).getOrThrow().getId(),entrtys.get(0).getOrThrow().getId())
            @Assert(V1,entrtys.get(0).getOrThrow().getFields().get(F1))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXautoclaimJustId() {
        let STREAM_NAME = "xpending-stream"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xpending-group"
        let MY_CONSUMER = "xpending-consumer"
        let MY_CONSUMER2 = "xpending-consumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0 ")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            let map1 = HashMap<String, StreamEntryID>()
            map1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var res1 = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1).block(1), map1)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ${MY_CONSUMER}")
            var pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3).consumer(MY_CONSUMER))
            println(pendingRange)

            sleep(100 * Duration.millisecond)

            println("XAUTOCLAIM ${STREAM_NAME} ${G1} ${MY_CONSUMER2} 50 0-0 COUNT 1 JUSTID")
            let (entryId, entrtys) = client.xautoclaimJustId(
                STREAM_NAME,
                G1,
                MY_CONSUMER2,
                50,
                StreamEntryID(),
                XAutoClaimParams().count(1)
            )

            print(entryId.toString() + ": ")
            println(entrtys)
            @Assert(1,entrtys.size)
            @Assert(pendingRange.get(0).getOrThrow().getId(),entrtys.get(0).getOrThrow())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXclaimJustId() {
        let STREAM_NAME = "xpending-stream"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xpending-group"
        let MY_CONSUMER = "xpending-consumer"
        let MY_CONSUMER2 = "xpending-consumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0 ")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            let map1 = HashMap<String, StreamEntryID>()
            map1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var res1 = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1).block(1), map1)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ${MY_CONSUMER}")
            var pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3).consumer(MY_CONSUMER))
            println(pendingRange)

            sleep(100 * Duration.millisecond)

            println(
                "XCLAIM ${STREAM_NAME} ${G1} ${MY_CONSUMER2} 50 ${pendingRange.get(0).getOrThrow().getId()} IDLE 0 RETRYCOUNT 0 JUSTID"
            )
            let streamEntryIDS = client.xclaimJustId(
                STREAM_NAME,
                G1,
                MY_CONSUMER2,
                50,
                XClaimParams().retryCount(0).idle(0),
                pendingRange.get(0).getOrThrow().getId()
            )
            println(streamEntryIDS)
            @Assert(1,streamEntryIDS.size)
            @Assert(pendingRange.get(0).getOrThrow().getId(),streamEntryIDS.get(0).getOrThrow())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXclaimWithParams() {
        let STREAM_NAME = "xpending-stream"
        let F1 = "f1"
        let V1 = "v1"
        let G1 = "xpending-group"
        let MY_CONSUMER = "xpending-consumer"
        let MY_CONSUMER2 = "xpending-consumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} 0-0 ")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            let map1 = HashMap<String, StreamEntryID>()
            map1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${MY_CONSUMER} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}"
            )
            var res1 = client.xreadGroup(G1, MY_CONSUMER, XReadGroupParams().count(1).block(1), map1)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ${MY_CONSUMER}")
            var pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3).consumer(MY_CONSUMER))
            println(pendingRange)

            sleep(100 * Duration.millisecond)

            println(
                "XCLAIM ${STREAM_NAME} ${G1} ${MY_CONSUMER2} 50 ${pendingRange.get(0).getOrThrow().getId()} IDLE 0 RETRYCOUNT 0"
            )
            let streamEntrys = client.xclaim(
                STREAM_NAME,
                G1,
                MY_CONSUMER2,
                50,
                XClaimParams().retryCount(0).idle(0),
                pendingRange.get(0).getOrThrow().getId()
            )
            println(streamEntrys)
            @Assert(1,streamEntrys.size)
            @Assert(pendingRange.get(0).getOrThrow().getId(),streamEntrys.get(0).getOrThrow().getId())
            @Assert(V1,streamEntrys.get(0).getOrThrow().getFields().get(F1))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXdel() {
        let STREAM_NAME = "xdel-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)
            if (let Some(id) <- id) {
            } else {
                @Assert(false)
            }

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id2 = client.xadd(STREAM_NAME, map)
            println(id2)
            if (let Some(id2) <- id2) {
            } else {
                @Assert(false)
            }

            println("XLEN ${STREAM_NAME}")
            var len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(2,len)

            println("XDEL ${STREAM_NAME} ${id.getOrThrow()}")
            len = client.xdel(STREAM_NAME, id.getOrThrow())
            println(len)
            @Assert(1,len)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(1,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXgroup() {
        let STREAM_NAME = "xgroup-stream"
        let F1 = "f1"
        let V1 = "v1"

        let G1 = "consumer-group-name"
        let G2 = "consumer-group-name1"
        let C1 = "myconsumer1"
        let C2 = "myconsumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)
            id = id.getOrThrow()

            println("XGROUP CREATE ${STREAM_NAME} ${G1} $")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            println("XGROUP SETID ${STREAM_NAME} ${G1} ${id}")
            res = client.xgroupSetID(STREAM_NAME, G1, id.getOrThrow())
            println(res)
            @Assert("OK",res)

            println("XGROUP CREATE ${STREAM_NAME} ${G2} ${StreamEntryID.LAST_ENTRY}")
            res = client.xgroupCreate(STREAM_NAME, G2, StreamEntryID.LAST_ENTRY, false)
            println(res)
            @Assert("OK",res)

            println("XGROUP DESTROY ${STREAM_NAME} ${G1}")
            var len = client.xgroupDestroy(STREAM_NAME, G1)
            println(len)

            println("XGROUP DELCONSUMER ${STREAM_NAME} ${G2} ${C1}")
            len = client.xgroupDelConsumer(STREAM_NAME, G2, C1)
            println(len)
            @Assert(0,len)

            println("XGROUP CREATECONSUMER ${STREAM_NAME} ${G2} ${C2}")
            var res1 = client.xgroupCreateConsumer(STREAM_NAME, G2, C2)
            println(res)
            @Assert(res1)

            println("XGROUP DELCONSUMER ${STREAM_NAME} ${G2} ${C2}")
            len = client.xgroupDelConsumer(STREAM_NAME, G2, C2)
            println(res)
            @Assert(0,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXlen() {
        let STREAM_NAME = "xlen-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            println("XLEN ${STREAM_NAME}")
            var len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(0,len)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(1,len)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            id = client.xadd(STREAM_NAME, map)
            println(id)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(2,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXpendingRange() {
        let STREAM_NAME = "xpendeing-stream"
        let F1 = "f1"
        let V1 = "v1"

        let G1 = "xpendeing-group"
        let C1 = "consumer1"
        let C2 = "consumer2"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)
            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var m1 = client.xadd(STREAM_NAME, map)
            println(m1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var m2 = client.xadd(STREAM_NAME, map)
            println(m2)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} $")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)

            let streamQeury = HashMap<String, StreamEntryID>()
            streamQeury.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println("XREADGROUP GROUP ${G1} ${C1} COUNT 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            var res1 = client.xreadGroup(G1, C1, XReadGroupParams().count(1), streamQeury)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XREADGROUP GROUP ${G1} ${C2} COUNT 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            res1 = client.xreadGroup(G1, C2, XReadGroupParams().count(1), streamQeury)
            if (let Some(res1) <- res1) {
                for ((stream, entity) in res1) {
                    print(stream + ": ")
                    println(entity)
                }
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} (0 + 5")
            var response = client.xpending(STREAM_NAME, G1, XPendingParams("(0", "+", 5))
            println(response)

            @Assert(2,response.size)
            @Assert(m1.getOrThrow(),response.get(0).getOrThrow().getId())
            @Assert(C1,response.get(0).getOrThrow().getConsumerName())

            @Assert(m2.getOrThrow(),response.get(1).getOrThrow().getId())
            @Assert(C2,response.get(1).getOrThrow().getConsumerName())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXpendingWithParams() {
        let STREAM_NAME = "xpendeing-stream"
        let F1 = "f1"
        let V1 = "v1"

        let G1 = "xpendeing-group"
        let C1 = "xpendeing-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)
            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XGROUP CREATE ${STREAM_NAME} ${G1} $")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)
            @Assert("OK",res)

            let streamQeury = HashMap<String, StreamEntryID>()
            streamQeury.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${C1} COUNT 1 BLOCK 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            var range = client.xreadGroup(G1, C1, XReadGroupParams().count(1).block(1), streamQeury)
            if (let Some(range) <- range) {
                for ((stream, entity) in range) {
                    print(stream + ": ")
                    println(entity)
                }
                @Assert(1,range.size)
                let (stream, entity) = range.get(0).getOrThrow()
                @Assert(1,entity.size)
                @Assert(V1,entity.get(0).getOrThrow().getFields().get(F1))
            } else {
                println("None")
                @Assert(false)
            }

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ${C1}")
            var pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3).consumer(C1))
            println(pendingRange)

            @Assert(1,pendingRange.size)
            @Assert(id1.getOrThrow(),pendingRange.get(0).getOrThrow().getId())
            @Assert(1,pendingRange.get(0).getOrThrow().getDeliveredTimes())
            @Assert(C1,pendingRange.get(0).getOrThrow().getConsumerName())

            println("XPENDING ${STREAM_NAME} ${G1} - + 3 ")
            pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().count(3))
            println(pendingRange)

            @Assert(1,pendingRange.size)
            @Assert(id1.getOrThrow(),pendingRange.get(0).getOrThrow().getId())
            @Assert(1,pendingRange.get(0).getOrThrow().getDeliveredTimes())
            @Assert(C1,pendingRange.get(0).getOrThrow().getConsumerName())

            println("XPENDING ${STREAM_NAME} ${G1} IDLE 60 - + 3 ")
            pendingRange = client.xpending(STREAM_NAME, G1, XPendingParams().idle(1 * 60 * 1000).count(3))
            println(pendingRange)

            @Assert(0,pendingRange.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXrange() {
        let STREAM_NAME = "xrange-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            println("XRANGE ${STREAM_NAME} - + 100")
            var range = client.xrange(STREAM_NAME, None, None, 100)
            println(range)
            @Assert(0,range.size)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id2 = client.xadd(STREAM_NAME, map)
            println(id2)

            println("XRANGE ${STREAM_NAME} - + 3")
            range = client.xrange(STREAM_NAME, None, None, 3)
            println(range)
            @Assert(2,range.size)

            println("XRANGE ${STREAM_NAME} ${id1} + 2")
            range = client.xrange(STREAM_NAME, id1, None, 2)
            println(range)
            @Assert(2,range.size)

            println("XRANGE ${STREAM_NAME}  ${id1} ${id2} 2")
            range = client.xrange(STREAM_NAME, id1, id2, 2)
            println(range)
            @Assert(2,range.size)

            println("XRANGE ${STREAM_NAME} ${id1} ${id2} 1")
            range = client.xrange(STREAM_NAME, id1, id2, 1)
            println(range)
            @Assert(1,range.size)

            println("XRANGE ${STREAM_NAME} ${id2} + 4")
            range = client.xrange(STREAM_NAME, id2, None, 4)
            println(range)
            @Assert(1,range.size)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id3 = client.xadd(STREAM_NAME, map)
            println(id3)

            println("XRANGE ${STREAM_NAME} ${id3} ${id3} 4")
            range = client.xrange(STREAM_NAME, id3, id3, 4)
            println(range)
            @Assert(1,range.size)

            println("XRANGE ${STREAM_NAME} - + ")
            range = client.xrange(STREAM_NAME, None, None)
            println(range)
            @Assert(3,range.size)

            println("XRANGE ${STREAM_NAME} - + ")
            range = client.xrange(STREAM_NAME, StreamEntryID.MINIMUM_ID, StreamEntryID.MAXIMUM_ID)
            println(range)
            @Assert(3,range.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXrangeExclusive() {
        let STREAM_NAME = "xrange-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id2 = client.xadd(STREAM_NAME, map)
            println(id2)

            println("XRANGE ${STREAM_NAME} ${id1} + 3")
            var range = client.xrange(STREAM_NAME, id1.getOrThrow().toString(), "+", 3)
            println(range)
            @Assert(2,range.size)

            println("XRANGE ${STREAM_NAME} ${id1} + 3")
            range = client.xrange(STREAM_NAME, "(" + id1.getOrThrow().toString(), "+", 3)
            println(range)
            @Assert(1,range.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXreadBlockZero() {
        let STREAM_NAME = "block0-stream"
        let F1 = "f1"
        let V1 = "v1"
        let syncCounter = SyncCounter(1)
        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let readId = AtomicOptionReference<StreamEntryID>()

            let fut = spawn {
                let client = TestUtils.buildUnifiedRedisClient()
                let map = HashMap<String, StreamEntryID>()
                map.put(STREAM_NAME, StreamEntryID())
                let startTime = DateTime.now()

                println("XREAD BLOCK 0 STREAMS ${STREAM_NAME} 0-0")
                syncCounter.dec()
                let res = client.xread(XReadParams().block(0), map)
                let endTime = DateTime.now()
                @Assert(endTime > startTime + 500 * Duration.millisecond)
                if (let Some(res) <- res) {
                    for ((stream, entry) in res) {
                        print(stream + ": ")
                        println(entry)
                    }
                    let (stream, entry) = res.get(0).getOrThrow()
                    readId.store(entry.get(0).getOrThrow().getId())
                } else {
                    @Assert(false)
                }
            }

            let map = HashMap<String, String>()
            map.put(F1, V1)

            syncCounter.waitUntilZero()
            sleep(1 * Duration.second)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            fut.get()

            @Assert(readId.load(),id1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXreadGroupWithParams() {
        let STREAM_NAME = "{testXreadGroupWithParams}stream1"
        let STREAM_NAME2 = "{testXreadGroupWithParams}stream2"
        let F1 = "f1"
        let V1 = "v1"

        let G1 = "xreadGroup-group"
        let C1 = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)
            client.del(STREAM_NAME2)

            let map = HashMap<String, String>()
            map.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XGROUP CREATE ${STREAM_NAME} ${G1}")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)

            let streamQeury1 = HashMap<String, StreamEntryID>()
            streamQeury1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println(
                "XREADGROUP GROUP ${G1} ${C1} COUNT 1 NOACK STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            var range = client.xreadGroup(G1, C1, XReadGroupParams().count(1).noack(), streamQeury1)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }
                @Assert(1,range.size)
                let (stream, entry) = range.get(0).getOrThrow()
                @Assert(1,entry.size)
            } else {
                println("None")
                @Assert(false)
            }

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            id1 = client.xadd(STREAM_NAME, map)
            println(id1)

            println("XADD ${STREAM_NAME2} * ${F1} ${V1}")
            id1 = client.xadd(STREAM_NAME2, map)
            println(id1)

            println("XGROUP CREATE ${STREAM_NAME2} ${G1}")
            res = client.xgroupCreate(STREAM_NAME2, G1, false)
            println(res)

            println(
                "XREADGROUP GROUP ${G1} ${C1} COUNT 1 NOACK STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            range = client.xreadGroup(G1, C1, XReadGroupParams().count(1).block(1).noack(), streamQeury1)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }
                @Assert(1,range.size)
                let (stream, entry) = range.get(0).getOrThrow()
                @Assert(1,entry.size)
            } else {
                println("None")
                @Assert(false)
            }

            let streamQuery23 = HashMap<String, StreamEntryID>()
            streamQuery23.put(STREAM_NAME, StreamEntryID())
            streamQuery23.put(STREAM_NAME2, StreamEntryID())

            println("XREADGROUP GROUP ${G1} ${C1} COUNT 1 NOACK STREAMS ${STREAM_NAME} 0-0 ${STREAM_NAME2} 0-0 ")
            range = client.xreadGroup(G1, C1, XReadGroupParams().count(1).block(1).noack(), streamQuery23)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }
                @Assert(2,range.size)
            } else {
                println("None")
                @Assert(false)
            }

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id2 = client.xadd(STREAM_NAME, map)
            println(id2)

            println(
                "XREADGROUP GROUP ${G1} ${C1} COUNT 1 NOACK STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            range = client.xreadGroup(G1, C1, XReadGroupParams().count(4).noack().block(100), streamQeury1)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }
                @Assert(1,range.size)
                let (stream, entry) = range.get(0).getOrThrow()
                @Assert(id2.getOrThrow(),entry.get(0).getOrThrow().getId())
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
            try {
                client.del(STREAM_NAME2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXreadGroupWithParamsWhenPendingMessageIsDiscarded() {
        let STREAM_NAME = "xreadGroup-discard-stream1"
        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "F3"
        let V3 = "V3"

        let G1 = "xreadGroup-group"
        let C1 = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            let map2 = HashMap<String, String>()
            map2.put(F2, V2)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map1)
            println(id1)

            println("XADD ${STREAM_NAME} * ${F2} ${V2}")
            var id2 = client.xadd(STREAM_NAME, map2)
            println(id2)

            println("XGROUP　CREATE ${STREAM_NAME} ${G1}")
            var res = client.xgroupCreate(STREAM_NAME, G1, false)
            println(res)

            let streamQeury1 = HashMap<String, StreamEntryID>()
            streamQeury1.put(STREAM_NAME, StreamEntryID.UNRECEIVED_ENTRY)

            println("XREADGROUP GROUP ${G1} ${C1} COUNT 1 STREAMS ${STREAM_NAME} ${StreamEntryID.UNRECEIVED_ENTRY}")
            var range = client.xreadGroup(G1, C1, XReadGroupParams().count(1), streamQeury1)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }

                @Assert(1,range.size)
                let (stream, entry) = range.get(0).getOrThrow()
                @Assert(1,entry.size)

                @Assert(id1.getOrThrow(),entry.get(0).getOrThrow().getId())
                @Assert(V1,entry.get(0).getOrThrow().getFields().get(F1))
            } else {
                println("None")
                @Assert(false)
            }

            let map3 = HashMap<String, String>()
            map3.put(F3, V3)

            println("XADD ${STREAM_NAME} * ${F3} ${V3}")
            id2 = client.xadd(STREAM_NAME, map3)
            println(id2)

            let streamQueryPending = HashMap<String, StreamEntryID>()
            streamQueryPending.put(STREAM_NAME, StreamEntryID())

            println("XREADGROUP GROUP ${G1} ${C1} COUNT 1 STREAMS ${STREAM_NAME} 0-0")
            range = client.xreadGroup(G1, C1, XReadGroupParams().count(1).noack(), streamQueryPending)
            if (let Some(range) <- range) {
                for ((stream, entry) in range) {
                    print(stream + ": ")
                    println(entry)
                }

                @Assert(1,range.size)
                let (stream, entry) = range.get(0).getOrThrow()
                @Assert(1,entry.size)

                @Assert(id1.getOrThrow(),entry.get(0).getOrThrow().getId())
                @Assert(V1,entry.get(0).getOrThrow().getFields().get(F1))
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXreadWithParams() {
        let STREAM_NAME = "{testXreadWithParams}stream1"
        let STREAM_NAME2 = "{testXreadWithParams}stream2"
        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "F3"
        let V3 = "V3"

        let G1 = "xreadGroup-group"
        let C1 = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)
            client.del(STREAM_NAME2)

            let streamQeury1 = HashMap<String, StreamEntryID>()
            streamQeury1.put(STREAM_NAME, StreamEntryID())

            println("XREAD COUNT 1 ${STREAM_NAME} 0-0")
            var res = client.xread(XReadParams().count(1), streamQeury1)
            if (let Some(res) <- res) {
                for ((stream, entry) in res) {
                    print(stream + ": ")
                    println(stream)
                }

                @Assert(false)
            } else {
                println("None")
            }

            println("XREAD ${STREAM_NAME} 0-0")
            res = client.xread(XReadParams(), streamQeury1)
            if (let Some(res) <- res) {
                for ((stream, entry) in res) {
                    print(stream + ": ")
                    println(stream)
                }
                @Assert(false)
            } else {
                println("None")
            }

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map1)
            println(id1)

            println("XADD ${STREAM_NAME2} * ${F2} ${V2}")
            var id2 = client.xadd(STREAM_NAME2, map1)
            println(id2)

            println("XREAD COUNT 1 BLOCK 1 ${STREAM_NAME} 0-0")
            var streams1 = client.xread(XReadParams().count(1).block(1), streamQeury1)
            if (let Some(streams1) <- streams1) {
                for ((stream, entry) in streams1) {
                    print(stream + ": ")
                    println(stream)
                }

                @Assert(1,streams1.size)
                let (stream, entry) = streams1.get(0).getOrThrow()
                @Assert(STREAM_NAME,stream)
                @Assert(1,entry.size)
                @Assert(id1.getOrThrow(),entry.get(0).getOrThrow().getId())
                @Assert(V1,entry.get(0).getOrThrow().getFields().get(F1))
            } else {
                println("None")
                @Assert(false)
            }

            let streamQeury2 = HashMap<String, StreamEntryID>()
            streamQeury2.put(STREAM_NAME, id1.getOrThrow())

            println("XREAD  BLOCK 1 ${STREAM_NAME} ${id1}")
            streams1 = client.xread(XReadParams().block(1), streamQeury2)
            if (let Some(streams1) <- streams1) {
                for ((stream, entry) in streams1) {
                    print(stream + ": ")
                    println(stream)
                }

                @Assert(false)
            } else {
                println("None")
            }

            println("XREAD ${STREAM_NAME} ${id1}")
            streams1 = client.xread(XReadParams(), streamQeury2)
            if (let Some(streams1) <- streams1) {
                for ((stream, entry) in streams1) {
                    print(stream + ": ")
                    println(stream)
                }

                @Assert(false)
            } else {
                println("None")
            }

            let streamQeury23 = HashMap<String, StreamEntryID>()
            streamQeury23.put(STREAM_NAME, StreamEntryID())
            streamQeury23.put(STREAM_NAME2, StreamEntryID())

            println("XREAD COUNT 2 BLOCK 1 STREAMS ${STREAM_NAME} ${STREAM_NAME2} 0-0 0-0 ")
            streams1 = client.xread(XReadParams().count(2).block(1), streamQeury23)
            if (let Some(streams1) <- streams1) {
                for ((stream, entry) in streams1) {
                    print(stream + ": ")
                    println(stream)
                }

                @Assert(2,streams1.size)
            } else {
                println("None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
                client.del(STREAM_NAME2)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXrevrange() {
        let STREAM_NAME = "xrevrange-stream"
        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "F3"
        let V3 = "V3"

        let G1 = "xreadGroup-group"
        let C1 = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            println("XREVRANGE ${STREAM_NAME} - + 100")
            var range = client.xrevrange(STREAM_NAME, None, None, 100)
            println(range)
            @Assert(0,range.size)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map1)
            println(id1)

            println("XADD ${STREAM_NAME} * ${F2} ${V2}")
            var id2 = client.xadd(STREAM_NAME, map1)
            println(id2)

            println("XREVRANGE ${STREAM_NAME} + - 3")
            range = client.xrevrange(STREAM_NAME, None, None, 3)
            println(range)
            @Assert(2,range.size)

            println("XREVRANGE ${STREAM_NAME} + ${id1} 2")
            range = client.xrevrange(STREAM_NAME, None, id1, 2)
            println(range)
            @Assert(2,range.size)

            println("XREVRANGE ${STREAM_NAME} ${id2} ${id1} 2")
            range = client.xrevrange(STREAM_NAME, id2, id1, 2)
            println(range)
            @Assert(2,range.size)

            println("XREVRANGE ${STREAM_NAME} ${id2} ${id1} 1")
            range = client.xrevrange(STREAM_NAME, id2, id1, 1)
            println(range)
            @Assert(1,range.size)

            println("XREVRANGE ${STREAM_NAME} + ${id2} 4")
            range = client.xrevrange(STREAM_NAME, None, id2, 4)
            println(range)
            @Assert(1,range.size)

            println("XADD ${STREAM_NAME} * ${F2} ${V2}")
            var id3 = client.xadd(STREAM_NAME, map1)
            println(id3)

            println("XREVRANGE ${STREAM_NAME} ${id3} ${id3} 4")
            range = client.xrevrange(STREAM_NAME, id3, id3, 4)
            println(range)
            @Assert(1,range.size)

            println("XREVRANGE ${STREAM_NAME} + -")
            range = client.xrevrange(STREAM_NAME, None, None)
            println(range)
            @Assert(3,range.size)

            println("XREVRANGE ${STREAM_NAME} + -")
            range = client.xrevrange(STREAM_NAME, StreamEntryID.MAXIMUM_ID, StreamEntryID.MINIMUM_ID)
            println(range)
            @Assert(3,range.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXrevrangeExclusive() {
        let STREAM_NAME = "xrevrange-stream"
        let F1 = "f1"
        let V1 = "v1"
        let F2 = "f2"
        let V2 = "v2"
        let F3 = "F3"
        let V3 = "V3"

        let G1 = "xreadGroup-group"
        let C1 = "xreadGroup-consumer"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            println("XADD ${STREAM_NAME} * ${F1} ${V1}")
            var id1 = client.xadd(STREAM_NAME, map1)
            println(id1)

            println("XADD ${STREAM_NAME} * ${F2} ${V2}")
            var id2 = client.xadd(STREAM_NAME, map1)
            println(id2)

            println("XREVRANGE ${STREAM_NAME} + ${id1} 2")
            var range = client.xrevrange(STREAM_NAME, "+", id1.getOrThrow().toString(), 2)
            println(range)
            @Assert(2,range.size)

            println("XREVRANGE ${STREAM_NAME} + (${id1} 2")
            range = client.xrevrange(STREAM_NAME, "+", "(${id1.getOrThrow().toString()}", 2)
            println(range)
            @Assert(1,range.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXtrim() {
        let STREAM_NAME = "xrevrange-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            for (i in 0..5) {
                println("XADD ${STREAM_NAME} * ${F1} ${V1}")
                var id1 = client.xadd(STREAM_NAME, map1)
                println(id1)
            }

            println("XLEN ${STREAM_NAME}")
            var len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(5,len)

            println("XTRIM ${STREAM_NAME} MAXLEN ~ 3")
            let res = client.xtrim(STREAM_NAME, 3, false)
            println(res)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(3,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }

    @TestCase
    public func testXtrimWithParams() {
        let STREAM_NAME = "xrevrange-stream"
        let F1 = "f1"
        let V1 = "v1"

        let client = redisClient.getOrThrow()
        try {
            client.del(STREAM_NAME)

            let map1 = HashMap<String, String>()
            map1.put(F1, V1)

            for (i in 1..=5) {
                println("XADD ${STREAM_NAME} * ${F1} ${V1}")
                var id1 = client.xadd(STREAM_NAME, StreamEntryID(0, i), map1)
                println(id1)
            }

            println("XLEN ${STREAM_NAME}")
            var len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(5,len)

            println("XTRIM ${STREAM_NAME} MAXLEN = 3")
            var res = client.xtrim(STREAM_NAME, XTrimParams().maxLen(3).exactTrimming())
            println(res)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(3,len)

            println("XTRIM ${STREAM_NAME} MINID = 0-4")
            res = client.xtrim(STREAM_NAME, XTrimParams().minId("0-4").exactTrimming())
            println(res)

            println("XLEN ${STREAM_NAME}")
            len = client.xlen(STREAM_NAME)
            println(len)
            @Assert(2,len)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.del(STREAM_NAME)
            } catch (ex: Exception) {
                ex.printStackTrace()
            }
        }
    }
}
