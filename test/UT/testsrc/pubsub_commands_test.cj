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
public class PubsubCommandsTest {
    private var redisClient: ?RedisClient = None<RedisClient>

    private var redisSubscriber: ?RedisSubscriber = None<RedisSubscriber>

    private let scriberListener = TestSubscriberListener()

    private let myTestChannel1 = "myTestChannel1"
    private let myTestChannel2 = "myTestChannel2"
    private let myGroupAChannel1 = "myGroupAChannel1"
    private let myGroupAPattern = "myGroupA*"
    private let myGroupBChannel1 = "myGroupBChannel1"
    private let myGroupBPattern = "myGroupB*"

    @BeforeAll
    protected func beforeAll(): Unit {
        let client = TestUtils.getRedisClient()
        this.redisClient = client
        let subscriber = TestUtils.getRedisSubscriber()
        subscriber.setSubscriberListener(scriberListener)
        redisSubscriber = subscriber

        println("PSUSCRIBE ${myGroupAPattern}")
        subscriber.psubscribe(myGroupAPattern)
        println("PSUSCRIBE ${myGroupBPattern}")
        subscriber.psubscribe(myGroupBPattern)
        println("SUSCRIBE ${myTestChannel1}")
        subscriber.subscribe(myTestChannel1)
        println("SUSCRIBE ${myTestChannel2}")
        subscriber.subscribe(myTestChannel2)
        let beginTime = DateTime.now() 
        while (true) {
            let channelAnsSubnums = client.pubsubNumSub(myTestChannel1, myTestChannel2)
            if (channelAnsSubnums.contains(myTestChannel2)) {
                break
            }
            let now = DateTime.now() 
            if (now.toUnixTimeStamp().toSeconds() - beginTime.toUnixTimeStamp().toSeconds() > 15) {
                @Assert(false)
            }
            sleep(Duration.millisecond * 100)
        }

    }

    @AfterAll
    protected func afterAll(): Unit {
        if (let Some(subscriber) <- redisSubscriber) {
            println("UNSUSCRIBE ${myTestChannel1}")
            subscriber.unsubscribe(myTestChannel1)
            println("UNSUSCRIBE ${myTestChannel2}")
            subscriber.unsubscribe(myTestChannel2)
            println("UNSUSCRIBE")
            subscriber.unsubscribe()
            println("PUNSUSCRIBE ${myGroupAPattern}")
            subscriber.punsubscribe(myGroupAPattern)
            println("PUNSUSCRIBE ${myGroupBPattern}")
            subscriber.punsubscribe(myGroupBPattern)
            println("PUNSUSCRIBE")
            subscriber.punsubscribe()
        }
    }

    @TestCase
    public func testPublish(): Unit {
        let client = redisClient.getOrThrow()
        let message1 = "testMessage1"
        let message2 = "testMessage2"
        try {
            println("PUBLISH ${myTestChannel1} ${message1}")
            var publisRes = client.publish(myTestChannel1, message1)
            println(publisRes)

            if (let Some((channel, message)) <- scriberListener.dequeueMessage()) {
                println("SubscriberListener receive message: (${channel}, ${message})")
                @Assert(channel, myTestChannel1)
                @Assert(message, message1)
            } else {
                println("SubscriberListener receive message: None")
                @Assert(false)
            }

            println("PUBLISH ${myTestChannel2} ${message2}")
            publisRes = client.publish(myTestChannel2, message2)
            println(publisRes)

            if (let Some((channel, message)) <- scriberListener.dequeueMessage()) {
                println("SubscriberListener receive message: (${channel}, ${message})")
                @Assert(channel, myTestChannel2)
                @Assert(message, message2)
            } else {
                println("SubscriberListener receive message: None")
                @Assert(false)
            }

            println("PUBLISH ${myGroupAChannel1} ${message1}")
            publisRes = client.publish(myGroupAChannel1, message1)
            println(publisRes)

            if (let Some((pattern, channel, message)) <- scriberListener.dequeuePMessage()) {
                println("SubscriberListener receive pmessage: (${pattern}, ${channel}, ${message})")
                @Assert(pattern, myGroupAPattern)
                @Assert(channel, myGroupAChannel1)
                @Assert(message, message1)
            } else {
                println("SubscriberListener receive pmessage: None")
                @Assert(false)
            }

            println("PUBLISH ${myGroupBChannel1} ${message2}")
            publisRes = client.publish(myGroupBChannel1, message2)
            println(publisRes)

            if (let Some((pattern, channel, message)) <- scriberListener.dequeuePMessage()) {
                println("SubscriberListener receive pmessage: (${pattern}, ${channel}, ${message})")
                @Assert(pattern, myGroupBPattern)
                @Assert(channel, myGroupBChannel1)
                @Assert(message, message2)
            } else {
                println("SubscriberListener receive pmessage: None")
                @Assert(false)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testPubsubChannels(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("PUBSUB CHANNELS")
            var channels = client.pubsubChannels()
            println(channels)

            println("PUBSUB CHANNELS myTestChannel*")
            channels = client.pubsubChannels("myTestChannel*")
            println(channels)
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testPubsubNumPat(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("PUBSUB NUMPAT")
            var count = client.pubsubNumPat()
            println(count)
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testPubsubNumSub(): Unit {
        let client = redisClient.getOrThrow()
        try {
            println("PUBSUB NUMSUB ${myTestChannel1}")
            var channelAnsSubnums = client.pubsubNumSub(myTestChannel1, myTestChannel2)
            println(channelAnsSubnums)
            @Assert(channelAnsSubnums.contains(myTestChannel1))
            @Assert(channelAnsSubnums.contains(myTestChannel2))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testSubscriberPing(): Unit {
        if (let Some(subscriber) <- redisSubscriber) {
            let pingMessage = "PINGWithMessage"

            try {
                println("PING")
                subscriber.ping()
                if (let Some(pongResponse) <- scriberListener.dequeuePongResponses()) {
                    println("SubscriberListener receive pong message: ${pongResponse}")
                    @Assert(pongResponse =="" || pongResponse == "PONG")
                } else {
                    println("SubscriberListener receive pong message: None")
                    @Assert(false)
                }

                println("PING ${pingMessage}")
                subscriber.ping(pingMessage)
                if (let Some(pongResponse) <- scriberListener.dequeuePongResponses()) {
                    println("SubscriberListener receive pong message: ${pongResponse}")
                    @Assert(pongResponse, pingMessage)
                } else {
                    println("SubscriberListener receive pong message: None")
                    @Assert(false)
                }
            } catch (ex: Exception) {
                ex.printStackTrace()
                @Assert(false)
            }
        }
    }
}

class TestSubscriberListener <: SubscriberListener {
    private let messages = LinkedBlockingQueue<(String, String)>()

    private let pmessages = LinkedBlockingQueue<(String, String, String)>()

    private let pongResponses = LinkedBlockingQueue<String>()

    private let dequeueTimeout = Duration.second * 3

    public func dequeueMessage(): ?(String, String) {
        return messages.dequeue(dequeueTimeout)
    }

    public func dequeuePMessage(): ?(String, String, String) {
        return pmessages.dequeue(dequeueTimeout)
    }

    public func dequeuePongResponses(): ?String {
        return pongResponses.dequeue(dequeueTimeout)
    }

    public func onMessage(channel: String, message: String): Unit {
        println("Receive mesage: ${message} from channel ${channel}")
        messages.add((channel, message))
    }

    public func onPMessage(pattern: String, channel: String, message: String): Unit {
        println("Receive pmesage: ${message} from channel ${channel}, pattern: ${pattern}")
        pmessages.add((pattern, channel, message))
    }

    public func onSubscribe(channel: String, subscribedChannels: Int64): Unit {
        println("Subcribe channel ${channel},  subscribedChannels: ${subscribedChannels}")
    }

    public func onUnsubscribe(channel: String, subscribedChannels: Int64): Unit {
        println("Unsubscribe channel ${channel},  subscribedChannels: ${subscribedChannels}")
    }

    public func onPUnsubscribe(pattern: String, subscribedChannels: Int64): Unit {
        println("PUnsubcribe pattern ${pattern},  subscribedChannels: ${subscribedChannels}")
    }

    public func onPSubscribe(pattern: String, subscribedChannels: Int64): Unit {
        println("PSubscribe pattern ${pattern},  subscribedChannels: ${subscribedChannels}")
    }

    public func onPong(message: String): Unit {
        println("Receive pong mesage: ${message}")
        pongResponses.add(message)
    }

    public func onExceptionCaught(ex: Exception): Unit {
        println("Caught exception: " + ex.message)
        ex.printStackTrace()
    }
}
