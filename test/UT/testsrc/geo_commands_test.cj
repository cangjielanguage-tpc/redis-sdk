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
public class GeospatialCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testGeoadd() {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("GEOADD ${key1} 1 2 a")
            var res = client.geoadd(key1, 1.0, 2.0, "a")
            println(res)
            @Assert(1,res)

            println("GEOADD ${key1} 2 3 a")
            res = client.geoadd(key1, 2.0, 3.0, "a")
            println(res)
            @Assert(0,res)

            let map = HashMap<String, GeoCoordinate>()
            map.add("a", GeoCoordinate(3.0, 4.0))
            map.add("b", GeoCoordinate(2.0, 3.0))
            map.add("c", GeoCoordinate(2.93332, 3.1230))

            println("GEOADD ${key1} 3 4 a 2 3 b 2.93332 3.1230 c")
            res = client.geoadd(key1, map)
            println(res)
            @Assert(2,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeoaddWithParams() {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("GEOADD ${key1} 1 2 a")
            var res = client.geoadd(key1, 1.0, 2.0, "a")
            println(res)
            @Assert(1,res)

            let map = HashMap<String, GeoCoordinate>()
            map.add("a", GeoCoordinate(3.0, 4.0))

            println("GEOADD ${key1} NX 3 4 a ")
            res = client.geoadd(key1, map, GeoAddParams().nx())
            println(res)
            @Assert(0,res)

            println("GEOADD ${key1} XX CH 3 4 a ")
            res = client.geoadd(key1, map, GeoAddParams().xx().ch())
            println(res)
            @Assert(1,res)

            map.clear()
            map.add("b", GeoCoordinate(6.0, 7.0))

            println("GEOADD ${key1} XX 6 7 b ")
            res = client.geoadd(key1, map, GeoAddParams().xx())
            println(res)
            @Assert(0,res)

            println("GEOADD ${key1} NX 6 7 b ")
            res = client.geoadd(key1, map, GeoAddParams().nx())
            println(res)
            @Assert(1,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeodist() {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            prepareGeoData()

            println("GEODIST ${key1} a b")
            var res = client.geodist(key1, "a", "b").getOrThrow()
            println(res)
            @Assert(157149,Int64(res))

            println("GEODIST ${key1} a b KM")
            res = client.geodist(key1, "a", "b", GeoUnit.KM).getOrThrow()
            println(res)
            @Assert(157,Int64(res))

            println("GEODIST ${key1} a b MI")
            res = client.geodist(key1, "a", "b", GeoUnit.MI).getOrThrow()
            println(res)
            @Assert(97,Int64(res))

            println("GEODIST ${key1} a b FT")
            res = client.geodist(key1, "a", "b", GeoUnit.FT).getOrThrow()
            println(res)
            @Assert(515583,Int64(res))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeohash() {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            prepareGeoData()

            println("GEOHASH ${key1} a b not")
            var res = client.geohash(key1, "a", "b", "not")
            println(res)
            @Assert(3,res.size)
            @Assert("s0dnu20t9j0",res[0])
            @Assert("s093jd0k720",res[1])
            @Assert(None,res[2])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeopos() {
        let client = redisClient.getOrThrow()
        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            prepareGeoData()

            println("GEOHASH ${key1} a b not")
            var res = client.geohash(key1, "a", "b", "not")
            println(res)
            @Assert(3,res.size)
            @Assert("s0dnu20t9j0",res[0])
            @Assert("s093jd0k720",res[1])
            @Assert(None,res[2])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeoradius() {
        let client = redisClient.getOrThrow()
        let key1 = "{testGeoradius}Sicily"
        let key2 = "{testGeoradius}SicilyStore"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println("GEOADD ${key1} 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUS ${key1} 15 37 200 KM DESC")
            var members = client.georadius(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortDescending()
            )
            println(members)
            @Assert(2,members.size)
            @Assert("Palermo",members[0].getMember())
            @Assert("Catania",members[1].getMember())

            println("GEORADIUS ${key1} 15 37 200 KM ASC COUNT 1")
            members = client.georadius(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1)
            )
            println(members)
            @Assert(1,members.size)

            println("GEORADIUS ${key1} 15 37 200 KM ASC COUNT 1 WITHCOORD WITHDIST WITHHASH")
            members = client.georadius(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1).withCoord().withDist().withHash()
            )
            println(members)
            @Assert(1,members.size)
            var response = members[0]
            @Assert(56.4413,response.getDistance())
            var coord = response.getCoordinate().getOrThrow()
            @Assert(abs(15.087269- coord.getLongitude())<= 1e-5)
            @Assert(abs(37.502669-coord.getLatitude())<= 1e-5)
            @Assert(3479447370796909,response.getRawScore())

            println("GEORADIUS ${key1} 15 37 200 KM ASC COUNT 1 ANY")
            members = client.georadius(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1, true)
            )
            println(members)
            @Assert(1,members.size)

            println("GEORADIUS ${key1} 15 37 200 KM STORE ${key2}")
            res = client.georadiusStore(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusStoreParam().store(key2)
            )
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key2} 0 -1")
            var res1 = client.zrange(key2, 0, -1)
            println(res1)
            @Assert(ArrayList<String>(["Palermo","Catania"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testGeoradiusStore() {
        let client = redisClient.getOrThrow()
        let key1 = "{testGeoradiusStore}Sicily"
        let key2 = "{testGeoradiusStore}SicilyStore"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println("GEOADD ${key1} 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUS ${key1} 15 37 200 KM STORE ${key2}")
            res = client.georadiusStore(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusStoreParam().store(key2)
            )
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key2} 0 -1")
            var res1 = client.zrange(key2, 0, -1)
            println(res1)
            @Assert(ArrayList<String>(["Palermo","Catania"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testGeoradiusReadonly() {
        let client = redisClient.getOrThrow()
        let key1 = "Sicily"

        try {
            TestUtils.deleteKey(client, key1)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println("GEOADD ${key1} 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUS_RO ${key1} 15 37 200 KM DESC")
            var members = client.georadiusReadonly(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortDescending()
            )
            println(members)
            @Assert(2,members.size)
            @Assert("Palermo",members[0].getMember())
            @Assert("Catania",members[1].getMember())

            println("GEORADIUS_RO ${key1} 15 37 200 KM ASC COUNT 1")
            members = client.georadiusReadonly(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1)
            )
            println(members)
            @Assert(1,members.size)

            println("GEORADIUS_RO ${key1} 15 37 200 KM ASC COUNT 1 WITHCOORD WITHDIST WITHHASH")
            members = client.georadiusReadonly(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1).withCoord().withDist().withHash()
            )
            println(members)
            @Assert(1,members.size)
            var response = members[0]
            @Assert(56.4413,response.getDistance())
            var coord = response.getCoordinate().getOrThrow()
            @Assert(abs(15.087269- coord.getLongitude())<= 1e-5)
            @Assert(abs(37.502669- coord.getLatitude())<= 1e-5)
            @Assert(3479447370796909,response.getRawScore())

            println("GEORADIUS_RO ${key1} 15 37 200 KM ASC COUNT 1 ANY")
            members = client.georadiusReadonly(
                key1,
                15.0,
                37.0,
                200.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1, true)
            )
            println(members)
            @Assert(1,members.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeoradiusByMember() {
        let client = redisClient.getOrThrow()
        let key1 = "{testGeoradiusByMember}Sicily"
        let key2 = "{testGeoradiusByMember}SicilyStore"
        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Agrigento", GeoCoordinate(13.583333, 37.316667))
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println(
                "GEOADD ${key1} 13.583333 37.316667 Agrigento 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUSBYMEMBER ${key1} Agrigento 100 KM")
            var members = client.georadiusByMember(key1, "Agrigento", 100.0, GeoUnit.KM)
            println(members)
            @Assert(2,members.size)

            println("GEORADIUSBYMEMBER ${key1} Agrigento 100 KM ASC")
            members = client.georadiusByMember(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending()
            )
            println(members)
            @Assert(2,members.size)
            @Assert("Agrigento",members[0].getMember())
            @Assert("Palermo",members[1].getMember())

            println("GEORADIUSBYMEMBER ${key1} Agrigento 100 KM ASC")
            members = client.georadiusByMember(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1).withCoord().withDist()
            )
            println(members)
            @Assert(1,members.size)
            var response = members[0]
            @Assert("Agrigento",response.getMember())
            @Assert(0.0,response.getDistance())
            var coord = response.getCoordinate().getOrThrow()
            @Assert(abs(13.583333- coord.getLongitude())<= 1e-5)
            @Assert(abs(37.316667-coord.getLatitude())<= 1e-5)

            println("GEORADIUSBYMEMBER ${key1} Agrigento 100 KM STORE ${key2}")
            res = client.georadiusByMemberStore(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusStoreParam().store(key2)
            )
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key2} 0 -1")
            var res1 = client.zrange(key2, 0, -1)
            println(res1)
            @Assert(ArrayList<String>(["Agrigento","Palermo"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testGeoradiusByMemberStore() {
        let client = redisClient.getOrThrow()
        let key1 = "{testGeoradiusByMemberStore}Sicily"
        let key2 = "{testGeoradiusByMemberStore}SicilyStore"
        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Agrigento", GeoCoordinate(13.583333, 37.316667))
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println(
                "GEOADD ${key1} 13.583333 37.316667 Agrigento 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUSBYMEMBER ${key1} Agrigento 100 KM STORE ${key2}")
            res = client.georadiusByMemberStore(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusStoreParam().store(key2)
            )
            println(res)
            @Assert(2,res)

            println("ZRANGE ${key2} 0 -1")
            var res1 = client.zrange(key2, 0, -1)
            println(res1)
            @Assert(ArrayList<String>(["Agrigento","Palermo"]),res1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testGeoradiusByMemberReadonly() {
        let client = redisClient.getOrThrow()
        let key1 = "Sicily"
        let key2 = "SicilyStore"
        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            let map = HashMap<String, GeoCoordinate>()
            map.add("Agrigento", GeoCoordinate(13.583333, 37.316667))
            map.add("Palermo", GeoCoordinate(13.361389, 38.115556))
            map.add("Catania", GeoCoordinate(15.087269, 37.502669))

            println(
                "GEOADD ${key1} 13.583333 37.316667 Agrigento 13.361389 38.115556 Palermo 15.087269 37.502669 Catania")
            var res = client.geoadd(key1, map)
            println(res)

            println("GEORADIUSBYMEMBER_RO ${key1} Agrigento 100 KM")
            var members = client.georadiusByMemberReadonly(key1, "Agrigento", 100.0, GeoUnit.KM)
            println(members)
            @Assert(2,members.size)

            println("GEORADIUSBYMEMBER_RO ${key1} Agrigento 100 KM ASC")
            members = client.georadiusByMemberReadonly(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending()
            )
            println(members)
            @Assert(2,members.size)
            @Assert("Agrigento",members[0].getMember())
            @Assert("Palermo",members[1].getMember())

            println("GEORADIUSBYMEMBER_RO ${key1} Agrigento 100 KM ASC")
            members = client.georadiusByMemberReadonly(
                key1,
                "Agrigento",
                100.0,
                GeoUnit.KM,
                GeoRadiusParam().sortAscending().count(1).withCoord().withDist()
            )
            println(members)
            @Assert(1,members.size)
            var response = members[0]
            @Assert("Agrigento",response.getMember())
            @Assert(0.0,response.getDistance())
            var coord = response.getCoordinate().getOrThrow()
            @Assert(abs(13.583333- coord.getLongitude())<= 1e-5)
            @Assert(abs(37.316667-coord.getLatitude())<= 1e-5)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testGeosearch() {
        let client = redisClient.getOrThrow()

        let key1 = "foo"

        try {
            TestUtils.deleteKey(client, key1)

            println("GEOADD ${key1} 2.1909389952632 41.433791470673 place1")
            var res = client.geoadd(key1, 2.1909389952632, 41.433791470673, "place1")
            println(res)

            println("GEOADD ${key1} 2.1873744593677 41.406342043777 place2")
            res = client.geoadd(key1, 2.1873744593677, 41.406342043777, "place2")
            println(res)

            println("GEOADD ${key1} 2.583333 41.316667 place3")
            res = client.geoadd(key1, 2.583333, 41.316667, "place3")
            println(res)

            println("GEOSEARCH ${key1} FROMLONLAT 2.191 41.433 BYRADIUS 1000 M")
            var members = client.geosearch(key1, GeoCoordinate(2.191, 41.433), 1000.0, GeoUnit.M)
            println(members)
            @Assert(1,members.size)
            @Assert("place1",members[0].getMember())

            println("GEOSEARCH ${key1} FROMLONLAT 2.191 41.433 BYRADIUS 3000 M DESC")
            members = client.geosearch(
                key1,
                GeoSearchParam().fromLonLat(GeoCoordinate(2.191, 41.433)).byRadius(3000.0, GeoUnit.M).sortDescending()
            )
            println(members)
            @Assert(2,members.size)
            @Assert("place2",members[0].getMember())

            println("GEOSEARCH ${key1} FROMMEMBER place3 BYRADIUS 1000 M")
            members = client.geosearch(key1, "place3", 1000.0, GeoUnit.KM)
            println(members)
            @Assert(3,members.size)

            println("GEOSEARCH ${key1} FROMMEMBER place1 BYRADIUS 100 KM COUNT 2 WITHCOORD WITHDIST WITHHASH")
            members = client.geosearch(
                key1,
                GeoSearchParam().fromMember("place1").byRadius(100.0, GeoUnit.KM).withCoord().withDist().withHash().
                    count(2)
            )
            println(members)
            @Assert(2,members.size)
            @Assert("place1",members[0].getMember())
            var response = members[1]
            @Assert("place2",response.getMember())

            println("GEOSEARCH ${key1} FROMMEMBER place3 BYBOX 100 100 KM")
            members = client.geosearch(key1, "place3", 100.0, 100.0, GeoUnit.KM)
            println(members)
            @Assert(3,members.size)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeosearchNegative() {
        let client = redisClient.getOrThrow()

        let key1 = "barcelona"

        try {
            TestUtils.deleteKey(client, key1)

            try {
                println("GEOSEARCH ${key1} BYRADIUS 3000 M BYBOX 300 300 M")
                let members = client.geosearch(
                    key1,
                    GeoSearchParam().byRadius(3000.0, GeoUnit.M).byBox(
                        300.0,
                        300.0,
                        GeoUnit.M
                    )
                )
                println(members)
                @Assert(false)
            } catch (ex: RedisException) {
                println(ex)
            }

            try {
                println("GEOSEARCH ${key1} FROMMEMBER foobar")
                let members = client.geosearch(key1, GeoSearchParam().fromMember("foobar"))
                println(members)
                @Assert(false)
            } catch (ex: RedisException) {
                println(ex)
            }

            try {
                println("GEOSEARCH ${key1} FROMMEMBER foobar FROMLONLAT 10 10")
                let members = client.geosearch(
                    key1,
                    GeoSearchParam().fromMember("foobar").fromLonLat(GeoCoordinate(10.0, 10.0))
                )
                println(members)
                @Assert(false)
            } catch (ex: RedisException) {
                println(ex)
            }

            try {
                println("GEOSEARCH ${key1} FROMMEMBER foobar FROMLONLAT 10 10")
                let members = client.geosearch(key1, GeoSearchParam().byRadius(10.0, GeoUnit.MI))
                println(members)
                @Assert(false)
            } catch (ex: RedisException) {
                println(ex)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
        }
    }

    @TestCase
    public func testGeosearchstore() {
        let client = redisClient.getOrThrow()

        let key1 = "{testGeosearchstore}foo"
        let key2 = "{testGeosearchstore}bar"

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)

            println("GEOADD ${key1} 2.1909389952632 41.433791470673 place1")
            var res = client.geoadd(key1, 2.1909389952632, 41.433791470673, "place1")
            println(res)

            println("GEOADD ${key1} 2.1873744593677 41.406342043777 place2")
            res = client.geoadd(key1, 2.1873744593677, 41.406342043777, "place2")
            println(res)

            println("GEOADD ${key1} 2.583333 41.316667 place3")
            res = client.geoadd(key1, 2.583333, 41.316667, "place3")
            println(res)

            println("GEOSEARCHSTORE ${key2} ${key1} FROMLONLAT 2.191 41.433 BYRADIUS 1000 M")
            var members = client.geosearchStore(key2, key1, GeoCoordinate(2.191, 41.433), 1000.0, GeoUnit.M)
            println(members)
            @Assert(1,members)

            println("GEOSEARCHSTORE ${key2} ${key1} FROMLONLAT 2.191 41.433 BYRADIUS 3000 M DESC")
            members = client.geosearchStore(
                key2,
                key1,
                GeoSearchParam().fromLonLat(GeoCoordinate(2.191, 41.433)).byRadius(3000.0, GeoUnit.M).sortDescending()
            )
            println(members)
            @Assert(2,members)

            println("GEOSEARCHSTORE ${key2} ${key1} FROMMEMBER place3 BYRADIUS 1000 M")
            members = client.geosearchStore(key2, key1, "place3", 1000.0, GeoUnit.KM)
            println(members)
            @Assert(3,members)

            println(
                "GEOSEARCHSTORE ${key2} ${key1} FROMMEMBER place1 BYRADIUS 100 KM COUNT 2 WITHCOORD WITHDIST WITHHASH")
            members = client.geosearchStore(
                key2,
                key1,
                GeoSearchParam().fromMember("place1").byRadius(100.0, GeoUnit.KM).count(2)
            )
            println(members)
            @Assert(2,members)

            println("GEOSEARCHSTORE ${key2} ${key1} FROMMEMBER place3 BYBOX 100 100 KM")
            members = client.geosearchStore(key2, key1, "place3", 100.0, 100.0, GeoUnit.KM)
            println(members)
            @Assert(3,members)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    private func prepareGeoData(): Unit {
        let key1 = "foo"
        let client = redisClient.getOrThrow()
        let map = HashMap<String, GeoCoordinate>()
        map.add("a", GeoCoordinate(3.0, 4.0))
        map.add("b", GeoCoordinate(2.0, 3.0))
        map.add("c", GeoCoordinate(3.314, 2.3241))

        println("GEOADD ${key1} 3 4 a 2 3 b 3.314 2.3241 c")
        var res = client.geoadd(key1, map)
        println(res)
        @Assert(3,res)
    }
}
