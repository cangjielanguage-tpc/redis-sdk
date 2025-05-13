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

package redis_sdk_test_utils.utils

internal import stdx.encoding.json.stream.*
internal import stdx.encoding.json.*
internal import std.fs.*
internal import std.collection.*
internal import std.convert.*
internal import std.sync.ReentrantMutex
internal import std.time.{Duration, DurationExtension}
internal import std.fs.Path
internal import std.fs.OpenOption
internal import redis_sdk.client.api.RedisException
internal import redis_sdk.client.api.ProtocolVersion
internal import redis_sdk.client.api.HostAndPort
internal import redis_sdk.client.RedisClient
internal import redis_sdk.client.UnifiedRedisClient
internal import redis_sdk.client.RedisClientBuilder
internal import redis_sdk.client.RedisClientConfigBase
internal import redis_sdk.client.RedisClientConfig
internal import redis_sdk.client.SentinelRedisClientBuilder
internal import redis_sdk.client.RedisSubscriber
internal import redis_sdk.client.RedisSubscriberBuilder
internal import redis_sdk.client.SentinelRedisClientConfig
internal import redis_sdk.client.SentinelRedisSubscriberBuilder
internal import redis_sdk.client.ClusterRedisClientConfig
internal import redis_sdk.client.ClusterRedisClientBuilder
internal import redis_sdk.client.ClusterRedisSubscriberBuilder

public class TestUtils {
    private static var password: ?String = None
    private static var clientConfig: ?RedisClientConfigBase = None

    // UnifiedRedisClient，支持哨兵模式/集群模式和单实例共有的命令执行
    private static var unifiedRedisClient: ?UnifiedRedisClient = None
    // RedisClient，连接单实例，或者哨兵模式中的master实例和集群模式中的单个实例，支持所有命令的执行
    private static var redisClient: ?RedisClient = None
    private static var redisSubscriber: ?RedisSubscriber = None

    private static let mutex = ReentrantMutex()

    public static func getPassword(): ?String {
        return password
    }

    public static func getClientConfig(): ?RedisClientConfigBase {
        return clientConfig
    }

    public static func getUnifiedRedisClient(): UnifiedRedisClient {
        if (let Some(unifiedRedisClient) <- TestUtils.unifiedRedisClient) {
            // 先使用缓存的RedisClient
            return unifiedRedisClient
        }

        synchronized(mutex) {
            if (let Some(unifiedRedisClient) <- TestUtils.unifiedRedisClient) {
                return unifiedRedisClient
            }

            // 没有缓存RedisClient，创建新的RedisClient
            let createdUnifiedRedisClient = buildUnifiedRedisClient()
            TestUtils.unifiedRedisClient = createdUnifiedRedisClient
            return createdUnifiedRedisClient
        }
    }

    /**
     * 新建UnifiedRedisClient
     */
    public static func buildUnifiedRedisClient() {
        let redisClientConfig = getRedisClientConfig()
        if (let Some(redisClientConfig) <- (redisClientConfig as RedisClientConfig)) {
            let builder = RedisClientBuilder.builder(redisClientConfig)
            return builder.build()
        } else if (let Some(sentinelConfig) <- (redisClientConfig as SentinelRedisClientConfig)) {
            let builder = SentinelRedisClientBuilder.builder(sentinelConfig)
            return builder.build()
        } else if (let Some(clusterConfig) <- (redisClientConfig as ClusterRedisClientConfig)) {
            if (let Some(unifiedRedisClient) <- TestUtils.unifiedRedisClient) {
                // 避免ClusterInfoCache缓存配置，导致创建出来的多个客户端为同一个底层连接无法解锁阻塞操作
                let cloneConfig = clusterConfig.clone()
                if (let Some(sendBufferSize) <- cloneConfig.sendBufferSize) {
                    cloneConfig.sendBufferSize = sendBufferSize + 16
                } else {
                    cloneConfig.sendBufferSize = 32768
                }
                let builder = ClusterRedisClientBuilder.builder(cloneConfig)
                return builder.build()
            } else {
                let builder = ClusterRedisClientBuilder.builder(clusterConfig)
                return builder.build()
            }
        }

        throw RedisException("Could not build RedisClient")
    }

    public static func getRedisClient(): RedisClient {
        if (let Some(redisClient) <- TestUtils.redisClient) {
            // 先使用缓存的RedisClient
            return redisClient
        }

        synchronized(mutex) {
            if (let Some(redisClient) <- TestUtils.redisClient) {
                return redisClient
            }

            // 没有缓存RedisClient，创建新的RedisClient
            let createdRedisClient = buildRedisClient()
            TestUtils.redisClient = createdRedisClient
            return createdRedisClient
        }
    }

    /**
     * 新建RedisClient
     */
    public static func buildRedisClient(): RedisClient {
        let redisClientConfig = getRedisClientConfig()
        if (let Some(redisClientConfig) <- (redisClientConfig as RedisClientConfig)) {
            let builder = RedisClientBuilder.builder(redisClientConfig)
            return builder.build()
        } else if (let Some(sentinelConfig) <- (redisClientConfig as SentinelRedisClientConfig)) {
            let sentinelInstanceConfig = RedisClientConfig()
            sentinelConfig.cloneTo(sentinelInstanceConfig)
            if (sentinelConfig.getSentinelHostAndPorts().size > 0) {
                let hostAndPort = sentinelConfig.getSentinelHostAndPorts()[0]
                // 使用Sentinel实例的用户名、密码、主机名和端口
                sentinelInstanceConfig.user = sentinelConfig.sentinelUser
                sentinelInstanceConfig.password = sentinelConfig.sentinelPassword
                sentinelInstanceConfig.host = hostAndPort.host
                sentinelInstanceConfig.port = hostAndPort.port
                let builder = RedisClientBuilder.builder(sentinelInstanceConfig)
                let sentinelInstanceClient = builder.build()

                // 获取master的地址
                if (let Some((address, port)) <- sentinelInstanceClient.sentinelGetMasterAddrByName(
                    sentinelConfig.masterName)) {
                    let masterInstanceConfig = RedisClientConfig()
                    sentinelConfig.cloneTo(masterInstanceConfig)
                    // 使用Master实例的用主机名和端口, Master实例的用户名、密码已经在clone时复制过去
                    masterInstanceConfig.host = address
                    masterInstanceConfig.port = UInt16.parse(port)

                    let builder = RedisClientBuilder.builder(masterInstanceConfig)
                    let masterInstanceClient = builder.build()
                    return masterInstanceClient
                }
            }
        } else if (let Some(clusterConfig) <- (redisClientConfig as ClusterRedisClientConfig)) {
            let redisClientConfig = RedisClientConfig()
            clusterConfig.cloneTo(redisClientConfig)
            if (clusterConfig.getClusterHostAndPorts().size > 0) {
                if (let Some(hostAndPort) <- clusterConfig.getClusterHostAndPorts().iterator().next()) {
                    // 随机取一个实例的地址
                    redisClientConfig.host = hostAndPort.host
                    redisClientConfig.port = hostAndPort.port
                    let builder = RedisClientBuilder.builder(redisClientConfig)
                    return builder.build()
                }
            }
        }

        throw RedisException("Could not build RedisClient")
    }

    public static func getRedisSubscriber() {
        if (let Some(redisSubscriber) <- TestUtils.redisSubscriber) {
            // 先使用缓存的RedisSubscriber
            return redisSubscriber
        }

        synchronized(mutex) {
            if (let Some(redisSubscriber) <- TestUtils.redisSubscriber) {
                return redisSubscriber
            }

            // 没有缓存RedisSubscriber，创建新的RedisSubscriber
            let createdRedisSubscriber = buildRedisSubscriber()
            TestUtils.redisSubscriber = createdRedisSubscriber
            return createdRedisSubscriber
        }
    }

    private static func buildRedisSubscriber() {
        let redisClientConfig = getRedisClientConfig()
        if (let Some(redisClientConfig) <- (redisClientConfig as RedisClientConfig)) {
            let builder = RedisSubscriberBuilder.builder(redisClientConfig)
            return builder.build()
        } else if (let Some(sentinelConfig) <- (redisClientConfig as SentinelRedisClientConfig)) {
            let builder = SentinelRedisSubscriberBuilder.builder(sentinelConfig)
            return builder.build()
        } else if (let Some(clusterConfig) <- (redisClientConfig as ClusterRedisClientConfig)) {
            let builder = ClusterRedisSubscriberBuilder.builder(clusterConfig)
            return builder.build()
        }

        throw RedisException("Could not build RedisSubscriber")
    }

    private static func getConfigJsonValue(path: Path): JsonObject {
        let file = File(path, OpenOption.Open(true, false))
        let size = file.length

        try {
            let buffer = Array<Byte>(size, item: 0)

            var readCount = 0
            var totalReadCount = 0
            while (totalReadCount <= size) {
                readCount = file.read(buffer)
                totalReadCount += size
            }

            let jsonExp = String.fromUtf8(buffer)
            let jsonVal = JsonValue.fromStr(jsonExp)
            let jsonObj = jsonVal.asObject()
            return jsonObj
        } finally {
            file.close()
        }
    }

    public static func getRedisClientConfig(): RedisClientConfigBase {
        if (let Some(clientConfig) <- TestUtils.clientConfig) {
            return clientConfig
        }

        synchronized(mutex) {
            if (let Some(clientConfig) <- TestUtils.clientConfig) {
                return clientConfig
            }

            let localClientConfig = buildRedisClientConfig()
            TestUtils.clientConfig = localClientConfig
            return localClientConfig
        }
    }

    private static func buildRedisClientConfig(): RedisClientConfigBase {
        let path = findEnvironmentConfigFile(Directory("."))
        let jsonObj = getConfigJsonValue(path)
        let redisClientConfig = createRedisClientConfig(jsonObj)

        if (let Some(jsonValue) <- jsonObj.get("respVersion")) {
            redisClientConfig.respVersion = ProtocolVersion.fromInteger(Int64.parse(getValue(jsonValue)))
        }

        if (let Some(jsonValue) <- jsonObj.get("user")) {
            let user = getValue(jsonValue)
            if (!user.isAsciiBlank()) {
                redisClientConfig.user = user
            }
        }

        if (let Some(jsonValue) <- jsonObj.get("password")) {
            let password = getValue(jsonValue)
            if (!password.isAsciiBlank()) {
                redisClientConfig.password = password.toArray()
                TestUtils.password = password
            }
        }

        if (let Some(jsonValue) <- jsonObj.get("waitConnectionTimeoutInSeconds")) {
            redisClientConfig.waitConnectionTimeout = Int64.parse(getValue(jsonValue)) * Duration.second
        }

        if (let Some(jsonValue) <- jsonObj.get("receiveBufferSize")) {
            redisClientConfig.receiveBufferSize = Int64.parse(getValue(jsonValue))
        }

        if (let Some(jsonValue) <- jsonObj.get("sendBufferSize")) {
            redisClientConfig.sendBufferSize = Int64.parse(getValue(jsonValue))
        }

        if (let Some(jsonValue) <- jsonObj.get("noDelay")) {
            redisClientConfig.noDelay = Bool.parse(getValue(jsonValue))
        }

        if (let Some(jsonValue) <- jsonObj.get("lingerInMills")) {
            redisClientConfig.linger = Int64.parse(getValue(jsonValue)) * Duration.millisecond
        }

        if (let Some(jsonValue) <- jsonObj.get("readTimeoutInSeconds")) {
            redisClientConfig.readTimeout = Int64.parse(getValue(jsonValue)) * Duration.second
        }

        if (let Some(jsonValue) <- jsonObj.get("writeTimeoutInSeconds")) {
            redisClientConfig.writeTimeout = Int64.parse(getValue(jsonValue)) * Duration.second
        }

        if (let Some(jsonValue) <- jsonObj.get("idleTimeoutInSeconds")) {
            redisClientConfig.idleTimeout = Int64.parse(getValue(jsonValue)) * Duration.second
        }

        if (let Some(jsonValue) <- jsonObj.get("threadPoolName")) {
            redisClientConfig.threadPoolName = getValue(jsonValue)
        }

        if (let Some(jsonValue) <- jsonObj.get("maxThreads")) {
            redisClientConfig.maxThreads = Int64.parse(getValue(jsonValue))
        }

        if (let Some(jsonValue) <- jsonObj.get("minThreads")) {
            redisClientConfig.minThreads = Int64.parse(getValue(jsonValue))
        }

        if (let Some(jsonValue) <- jsonObj.get("threadIdleTimeoutInSeconds")) {
            redisClientConfig.threadIdleTimeout = Int64.parse(getValue(jsonValue)) * Duration.second
        }

        return redisClientConfig
    }

    private static func createRedisClientConfig(jsonObj: JsonObject): RedisClientConfigBase {
        if (let Some(jsonValue) <- jsonObj.get("redisServiceType")) {
            let redisServiceType = getValue(jsonValue)
            match (redisServiceType) {
                case "single_instance" => if (let Some(single_instance) <- jsonObj.get("single_instance")) {
                    return createSingleInstanceRedisClientConfig(single_instance.asObject())
                } else {
                    throw Exception("Single instance config is not provided")
                }
                case "sentinels" => if (let Some(sentinels) <- jsonObj.get("sentinels")) {
                    return createSentinelRedisClientConfig(sentinels.asObject())
                } else {
                    throw Exception("Sentinels config is not provided")
                }
                case "clusters" => if (let Some(clusters) <- jsonObj.get("clusters")) {
                    return createClusterRedisClientConfig(clusters.asObject())
                } else {
                    throw Exception("Clusters config is not provided")
                }
                case _ => throw Exception("Unsupported redisServiceType: ${redisServiceType}")
            }
        } else {
            throw Exception("redisServiceType is required")
        }
    }

    /**
     * 创建连接单个Redis服务的配置
     */
    private static func createSingleInstanceRedisClientConfig(jsonObj: JsonObject): RedisClientConfig {
        let redisClientConfig = RedisClientConfig()
        if (let Some(jsonValue) <- jsonObj.get("host")) {
            redisClientConfig.host = getValue(jsonValue)
        } else {
            throw Exception("host is required")
        }

        if (let Some(jsonValue) <- jsonObj.get("port")) {
            redisClientConfig.port = UInt16.parse(getValue(jsonValue))
        } else {
            throw Exception("port is required")
        }

        return redisClientConfig
    }

    /**
     * 创建连接哨兵模式Redis的配置
     */
    private static func createSentinelRedisClientConfig(jsonObj: JsonObject): SentinelRedisClientConfig {
        let masterName: String
        if (let Some(jsonValue) <- jsonObj.get("masterName")) {
            masterName = getValue(jsonValue)
        } else {
            throw Exception("masterName is required")
        }

        let sentinelClientConfig = SentinelRedisClientConfig(masterName)
        if (let Some(jsonValue) <- jsonObj.get("sentinelAddresses")) {
            let sentinelAddresses = getValue(jsonValue)
            let allAddresss = sentinelAddresses.split(",")
            for (address in allAddresss) {
                let hostAndPort = address.split(":")
                sentinelClientConfig.addSentinelHostAndPort(HostAndPort(hostAndPort[0], UInt16.parse(hostAndPort[1])))
            }
        } else {
            throw Exception("sentinelAddresses is required")
        }

        if (let Some(jsonValue) <- jsonObj.get("sentinelUser")) {
            let sentinelUser = getValue(jsonValue)
            if (!sentinelUser.isAsciiBlank()) {
                sentinelClientConfig.sentinelUser = sentinelUser
            }
        }

        if (let Some(jsonValue) <- jsonObj.get("sentinelPassword")) {
            let sentinelPassword = getValue(jsonValue)
            if (!sentinelPassword.isAsciiBlank()) {
                sentinelClientConfig.sentinelPassword = sentinelPassword.toArray()
            }
        }

        return sentinelClientConfig
    }

    /**
     * 创建连接集群模式的Redis配置
     */
    private static func createClusterRedisClientConfig(jsonObj: JsonObject): ClusterRedisClientConfig {
        let clusterClientConfig = ClusterRedisClientConfig()
        if (let Some(jsonValue) <- jsonObj.get("clusterAddresses")) {
            let clusterAddresses = getValue(jsonValue)
            let allAddresss = clusterAddresses.split(",")
            for (address in allAddresss) {
                let hostAndPort = address.split(":")
                clusterClientConfig.addClusterHostAndPort(HostAndPort(hostAndPort[0], UInt16.parse(hostAndPort[1])))
            }
        } else {
            throw Exception("clusterAddresses is required")
        }

        return clusterClientConfig
    }

    private static func findEnvironmentConfigFile(currentDir: Directory): Path {
        let path = currentDir.info.path
        let environmentPath = path.join("environment.json")
        try {
            if (File.exists(environmentPath)) {
                return environmentPath
            }
        } catch (ex: FSException) {
            ex.printStackTrace()
        }

        var checkDirInfo = currentDir.info
        while (let Some(parentInfo) <- checkDirInfo.parentDirectory) {
            let environmentPath = parentInfo.path.join("environment.json")
            try {
                if (File.exists(environmentPath)) {
                    return environmentPath
                }
            } catch (ex: FSException) {
                ex.printStackTrace()
            }

            checkDirInfo = parentInfo
        }

        throw Exception("Could not find file: environment.json")
    }

    private static func getValue(jsonValue: JsonValue): String {
        match (jsonValue.kind()) {
            case JsString => if (let Some(jsonStr) <- (jsonValue as JsonString)) {
                return jsonStr.getValue()
            } else {
                throw RedisException("Only JsString type is accept")
            }

            case _ => throw RedisException("Only JsString type is accept")
        }
    }

    public static func generateLengthedString(size: Int64): String {
        var i = 0
        let builder = StringBuilder(size)
        while (i < size) {
            builder.append(Rune(b'0' + UInt8(i % 75)))
            builder.append()
            i++
        }

        return builder.toString()
    }

    public static func deleteKey(redisClient: UnifiedRedisClient, key: String) {
        try {
            println("DEL ${key}")
            var status = redisClient.del(key)
            println(status)
        } catch (ex: Exception) {
            ex.printStackTrace()
        }
    }

    public static func extractToNoneOptionList(srcArray: ArrayList<?String>) {
        let result = ArrayList<String>()
        for (item in srcArray) {
            if (let Some(item) <- item) {
                result.append(item)
            } else {
                throw Exception("None Value")
            }
        }

        return result
    }

    public static func deviationTime(expireTime: Int64): Int64 {
        return (expireTime * 110) / 100
    }
}
