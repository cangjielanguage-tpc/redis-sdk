from std import collection.LinkedList
from std import time.Duration
from std import time.DurationExtension
from std import sync.sleep
from hyperion import hyperion.buffer.ByteBuffer
from hyperion import hyperion.logadapter.*
from hyperion import hyperion.transport.LengthBasedFrameCodec
from hyperion import hyperion.transport.LengthBasedFrameEncoder
from hyperion import hyperion.transport.LengthBasedFrameDecoder
from hyperion import hyperion.transport.ProtocolCodecFilter
from hyperion import hyperion.transport.ByteAndStringCodec
from hyperion import hyperion.transport.ProtocolCodecFilter
from hyperion import hyperion.transport.IoSession
from hyperion import hyperion.transport.IoFilter
from hyperion import hyperion.transport.ClientEndpointConfig
from hyperion import hyperion.transport.ClientTcpEndpoint
from hyperion import hyperion.threadpool.ThreadPoolConfig
from hyperion import hyperion.threadpool.ThreadPoolFactory
from redis_sdk import redis.client.commands.*
from redis_sdk import redis.client.commands.impl.*
from redis_sdk import redis.client.api.*
from redis_sdk import redis.client.*

main() {
    let builder = ClusterRedisClientBuilder.builder()
    builder.addClusterHostAndPort("127.0.0.1", 7080)
    builder.addClusterHostAndPort("127.0.0.1", 7081)
    builder.addClusterHostAndPort("127.0.0.1", 7082)
    builder.readTimeout(Duration.second * 60)
    builder.writeTimeout(Duration.second * 30)
    builder.receiveBufferSize(32768)
    builder.sendBufferSize(32768)
    let clusterclient = builder.build()

    let shardSubscriberBuilder = ShardRedisSubscriberBuilder.builder()
    shardSubscriberBuilder.addClusterHostAndPort("127.0.0.1", 7080)
    shardSubscriberBuilder.addClusterHostAndPort("127.0.0.1", 7081)
    shardSubscriberBuilder.addClusterHostAndPort("127.0.0.1", 7082)
    shardSubscriberBuilder.readTimeout(Duration.second * 60)
    shardSubscriberBuilder.writeTimeout(Duration.second * 30)
    shardSubscriberBuilder.receiveBufferSize(32768)
    shardSubscriberBuilder.sendBufferSize(32768)
    let shardRedisSubscriber = shardSubscriberBuilder.build()

    let listener = PrintSSubscriberListener()
    shardRedisSubscriber.setShardSubscriberListener(listener)
    shardRedisSubscriber.ssubscribe("MyChannel")

    for (i in 1..10) {
        clusterclient.spublish("MyChannel", "Shard-Message-${i}")
    }

    sleep(Duration.second * 3)

    shardRedisSubscriber.sunsubscribe("MyChannel")
    shardRedisSubscriber.sunsubscribe()

    sleep(Duration.second * 3)
}

public class PrintSSubscriberListener <: ShardSubscriberListener {
    public func onSMessage(channel: String, message: String): Unit {
        println("Receive smesage: ${message} from channel ${channel}")
    }

    public func onSSubscribe(channel: String, subscribedChannels: Int64): Unit {
        println("SSubcribe channel ${channel},  subscribedChannels: ${subscribedChannels}")
    }

    public func onSUnsubscribe(channel: String, subscribedChannels: Int64): Unit {
        println("SUnsubscribe channel ${channel},  subscribedChannels: ${subscribedChannels}")
    }

    public func onPong(message: String): Unit {
        println("Recive pong mesage: ${message}")
    }

    public func onExceptionCaught(ex: Exception): Unit {
        println("Caught exception: " + ex.message)
        ex.printStackTrace()
    }
}
