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

package redis_sdk.client.commands.impl

public class ControlCommandsBuilderImpl <: ControlCommandsBuilder {
    public func role(): ParameterizedRedisCommand<ReplicationRole> {
        let command = ParameterizedRedisCommand<ReplicationRole>(CommandType.ROLE, RoleBuilder())
        return command
    }

    public func memoryDoctor(): ParameterizedRedisCommand<String> {
        let commandArgs = CommandArgs().add(CommandKeyword.DOCTOR)
        let command = ParameterizedRedisCommand<String>(
            CommandType.MEMORY,
            commandArgs,
            ResponseBuilderFactory.stringBuilder
        )
        return command
    }

    public func memoryPurge(): ParameterizedRedisCommand<String> {
        let commandArgs = CommandArgs().add(CommandKeyword.PURGE)
        let command = ParameterizedRedisCommand<String>(
            CommandType.MEMORY,
            commandArgs,
            ResponseBuilderFactory.stringBuilder
        )
        return command
    }

    public func memoryStats(): ParameterizedRedisCommand<MemoryStat> {
        let commandArgs = CommandArgs().add(CommandKeyword.STATS)
        let command = ParameterizedRedisCommand(CommandType.MEMORY, commandArgs, MemoryStatBuidler())
        return command
    }
}

public class RoleBuilder <: ResponseBuilder<ReplicationRole> {
    public func build(redisMessage: RedisMessage): ReplicationRole {
        if (let Some(arraysMessage) <- (redisMessage as ArraysRedisMessage)) {
            if (let Some(children) <- arraysMessage.getValue()) {
                let roleName = ResponseBuilderFactory.stringBuilder.build(children[0])
                let role = buildRole(roleName, children)
                return role
            }
        }

        throw RedisException("Incompatible type, ${redisMessage.getType()} is not the expect type")
    }

    private func buildRole(roleName: String, children: ArrayList<RedisMessage>): ReplicationRole {
        match (roleName) {
            case "master" =>
                let replicaOffset = ResponseBuilderFactory.integerBuilder.build(children[1])
                let replicas = ArrayList<Replica>()
                if (let Some(arraysMessage) <- (children[2] as ArraysRedisMessage)) {
                    if (let Some(children) <- arraysMessage.getValue()) {
                        for (child in children) {
                            let replica = buildReplica(child)
                            replicas.append(replica)
                        }
                    }
                }
                let masterRole = MasterRole(roleName, replicaOffset, replicas)
                return masterRole
            case "slave" =>
                let host = ResponseBuilderFactory.stringBuilder.build(children[1])
                let port = ResponseBuilderFactory.integerBuilder.build(children[2])
                let state = ResponseBuilderFactory.stringBuilder.build(children[3])
                let replicaOffset = ResponseBuilderFactory.integerBuilder.build(children[4])
                return SlaveRole(roleName, host, port, state, replicaOffset)
            case "sentinel" =>
                let instances = ResponseBuilderFactory.listOfStringBuilder.build(children[1])
                return SentinelRole(roleName, instances)
            case _ => { => }
        }
        throw Exception()
    }

    private func buildReplica(child: RedisMessage): Replica {
        if (let Some(arraysMessage) <- (child as ArraysRedisMessage)) {
            if (let Some(children) <- arraysMessage.getValue()) {
                let host = ResponseBuilderFactory.stringBuilder.build(children[0])
                let port = ResponseBuilderFactory.stringBuilder.build(children[1])
                let ackOffset = ResponseBuilderFactory.stringBuilder.build(children[2])
                let replica = Replica(host, port, ackOffset)
                return replica
            }
        }

        throw RedisException("Incompatible type, ${child.getType()} is not the expect type")
    }
}

/**
 * MEMORY SATA命令的响应解析器
 */
public class MemoryStatBuidler <: ResponseBuilder<MemoryStat> {
    public func build(redisMessage: RedisMessage): MemoryStat {
        let keyValues = ResponseBuilderFactory.listOfKeyValueBuilder.build(redisMessage)
        let memoryStat = MemoryStat()
        for (keyValue in keyValues) {
            let titleMessage = keyValue.getKey()
            let contentMessage = keyValue.getValue()
            let key = ResponseBuilderFactory.stringBuilder.build(titleMessage)
            buildMemoryStat(key, contentMessage, memoryStat)
        }

        return memoryStat
    }

    private func buildMemoryStat(title: String, contentMessage: RedisMessage, memoryStat: MemoryStat): Unit {
        match (title) {
            case "peak.allocated" =>
                let peakAllocated = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.peakAllocated = peakAllocated
                memoryStat.memorystat.put(title, peakAllocated)
            case "total.allocated" =>
                let totalAllocated = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.totalAllocated = totalAllocated
                memoryStat.memorystat.put(title, totalAllocated)
            case "startup.allocated" =>
                let startupAllocated = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.startupAllocated = startupAllocated
                memoryStat.memorystat.put(title, startupAllocated)
            case "replication.backlog" =>
                let replicationBacklog = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.replicationBacklog = replicationBacklog
                memoryStat.memorystat.put(title, replicationBacklog)
            case "clients.slaves" =>
                let clientsSlaves = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.clientsSlaves = clientsSlaves
                memoryStat.memorystat.put(title, clientsSlaves)
            case "clients.normal" =>
                let clientsNormal = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.clientsNormal = clientsNormal
                memoryStat.memorystat.put(title, clientsNormal)
            case "cluster.links" =>
                let clusterLinks = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.clusterLinks = clusterLinks
                memoryStat.memorystat.put(title, clusterLinks)
            case "aof.buffer" =>
                let aofBuffer = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.aofBuffer = aofBuffer
                memoryStat.memorystat.put(title, aofBuffer)
            case "lua.caches" =>
                let luaCaches = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.luaCaches = luaCaches
                memoryStat.memorystat.put(title, luaCaches)
            case "functions.caches" =>
                let functionsCaches = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.functionsCaches = functionsCaches
                memoryStat.memorystat.put(title, functionsCaches)
            case "overhead.total" =>
                let overheadTotal = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.overheadTotal = overheadTotal
                memoryStat.memorystat.put(title, overheadTotal)
            case "keys.count" =>
                let keysCount = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.keysCount = keysCount
                memoryStat.memorystat.put(title, keysCount)
            case "keys.bytes-per-key" =>
                let keysBytesPerKey = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.keysBytesPerKey = keysBytesPerKey
                memoryStat.memorystat.put(title, keysBytesPerKey)
            case "dataset.bytes" =>
                let datasetBytes = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.datasetBytes = datasetBytes
                memoryStat.memorystat.put(title, datasetBytes)
            case "allocator.allocated" =>
                let allocatorAllocated = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.allocatorAllocated = allocatorAllocated
                memoryStat.memorystat.put(title, allocatorAllocated)
            case "allocator.active" =>
                let allocatorActive = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.allocatorActive = allocatorActive
                memoryStat.memorystat.put(title, allocatorActive)
            case "allocator.resident" =>
                let allocatorResident = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.allocatorResident = allocatorResident
                memoryStat.memorystat.put(title, allocatorResident)
            case "allocator-fragmentation.bytes" =>
                let allocatorFragmentationBytes = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.allocatorFragmentationBytes = allocatorFragmentationBytes
                memoryStat.memorystat.put(title, allocatorFragmentationBytes)
            case "allocator-rss.bytes" =>
                let allocatorRssBytes = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.allocatorRssBytes = allocatorRssBytes
                memoryStat.memorystat.put(title, allocatorRssBytes)
            case "rss-overhead.bytes" =>
                let rssOverheadBytes = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.rssOverheadBytes = rssOverheadBytes
                memoryStat.memorystat.put(title, rssOverheadBytes)
            case "fragmentation.bytes" =>
                let rssOverheadBytes = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                memoryStat.rssOverheadBytes = rssOverheadBytes
                memoryStat.memorystat.put(title, rssOverheadBytes)
            case "dataset.percentage" =>
                let datasetPercentage = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.datasetPercentage = datasetPercentage
                memoryStat.memorystat.put(title, datasetPercentage)
            case "peak.percentage" =>
                let peakPercentage = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.peakPercentage = peakPercentage
                memoryStat.memorystat.put(title, peakPercentage)
            case "allocator-fragmentation.ratio" =>
                let allocatorFragmentationRatio = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.allocatorFragmentationRatio = allocatorFragmentationRatio
                memoryStat.memorystat.put(title, allocatorFragmentationRatio)
            case "allocator-rss.ratio" =>
                let allocatorRssRatio = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.allocatorRssRatio = allocatorRssRatio
                memoryStat.memorystat.put(title, allocatorRssRatio)
            case "rss-overhead.ratio" =>
                let rssOverheadRatio = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.rssOverheadRatio = rssOverheadRatio
                memoryStat.memorystat.put(title, rssOverheadRatio)
            case "fragmentation" =>
                let fragmentation = ResponseBuilderFactory.doubleBuilder.build(contentMessage)
                memoryStat.fragmentation = fragmentation
                memoryStat.memorystat.put(title, fragmentation)
            case _ => if (title.startsWith("db.")) {
                let dbIndex = Int64.parse(title[3..title.size])
                let dbMemoryStat = buildDbMemoryStat(dbIndex, contentMessage)
                memoryStat.addDbMemoryStat(dbMemoryStat)
            }
        }
    }

    private func buildDbMemoryStat(dbIndex: Int64, contentMessage: RedisMessage): DBMemoryStat {
        let keyValues = ResponseBuilderFactory.listOfKeyValueBuilder.build(contentMessage)
        let dbMemoryStat = DBMemoryStat()
        dbMemoryStat.dbIndex = dbIndex
        for (keyValue in keyValues) {
            let titleMessage = keyValue.getKey()
            let contentMessage = keyValue.getValue()
            let key = ResponseBuilderFactory.stringBuilder.build(titleMessage)
            buildDbMemoryStat(key, contentMessage, dbMemoryStat)
        }

        return dbMemoryStat
    }

    private func buildDbMemoryStat(title: String, contentMessage: RedisMessage, dbMemoryStat: DBMemoryStat): Unit {
        match (title) {
            case "overhead.hashtable.main" =>
                let overheadHashtableMain = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                dbMemoryStat.overheadHashtableMain = overheadHashtableMain
                dbMemoryStat.dbMemoryStat.put(title, overheadHashtableMain)
            case "overhead.hashtable.expires" =>
                let overheadHashtableExpires = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                dbMemoryStat.overheadHashtableMain = overheadHashtableExpires
                dbMemoryStat.dbMemoryStat.put(title, overheadHashtableExpires)
            case "overhead.hashtable.slot-to-keys" =>
                let overheadHashtableSlotToKeys = ResponseBuilderFactory.integerBuilder.build(contentMessage)
                dbMemoryStat.overheadHashtableSlotToKeys = overheadHashtableSlotToKeys
                dbMemoryStat.dbMemoryStat.put(title, overheadHashtableSlotToKeys)
            case _ => { => } // ignore
        }
    }
}
