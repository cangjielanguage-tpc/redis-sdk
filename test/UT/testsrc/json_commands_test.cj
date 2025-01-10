/**
 * Copyright 2024 flipped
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

import std.unittest.*
import std.unittest.testmacro.*

@Test
public class JsonCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testJsonset(): Unit {
        let client = redisClient.getOrThrow()

        let key = "doc"
        let value = '{"f1": {"a":1}, "f2":{"a":2}}'

        try {
            TestUtils.deleteKey(client, key)
            var res = client.jsonset(key, "$", value)
            @Assert("OK",res)

            var noneRes = client.jsonset(key, "$", value, JsonSetParams().nx())
            @Assert(None, noneRes)

            var okRes = client.jsonset(key, "$", value, JsonSetParams().xx())
            @Assert("OK", okRes.getOrThrow())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonmset(): Unit {
        let client = redisClient.getOrThrow()
        let key1 = "doc1"
        let key2 = "doc2"
        let key3 = "doc3"
        let value1 = '{"a":1}'
        let value2 = '{"f":{"a":2}}'
        let value3 = '{"f1":{"a":0},"f2":{"a":0}}'
        let keyspathsvalues: Array<(String, String, String)> = [(key1, "$", value1), (key2, "$", value2),
            (key3, "$", value3)]

        try {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
            var ok = client.jsonmset(keyspathsvalues)
            @Assert("OK",ok)
            var res = client.jsonmget([key1, key2, key3], "$")
            var template = ArrayList<?String>()
            template.append("[{\"a\":1}]")
            template.append("[{\"f\":{\"a\":2}}]")
            template.append("[{\"f1\":{\"a\":0},\"f2\":{\"a\":0}}]")
            @Assert(template,res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
            TestUtils.deleteKey(client, key3)
        }
    }

    @TestCase
    public func testJsonget(): Unit {
        let client = redisClient.getOrThrow()

        let key = "doc"
        let value = '{"a":2, "b": 3, "nested": {"a": 4, "b": null}}'

        try {
            var res = client.jsonget("not_exist", "$")
            @Assert(None,res)

            TestUtils.deleteKey(client, key)
            res = client.jsonset(key, "$", value)
            res = client.jsonget(key, "$")
            @Assert('[{\"a\":2,\"b\":3,\"nested\":{\"a\":4,\"b\":null}}]', res.getOrThrow())

            res = client.jsonget(key, "$", JsonGetParams().ident("\t").newline("\n").space(" "))
            @Assert('[\n\t{\n\t\t\"a\": 2,\n\t\t\"b\": 3,\n\t\t\"nested\": {\n\t\t\t\"a\": 4,\n\t\t\t\"b\": null\n\t\t}\n\t}\n]', res.getOrThrow())
            res = client.jsonget(key, "$.a", JsonGetParams().ident("\t").newline("\n").space(" "))
            @Assert('[\n\t2\n]', res.getOrThrow())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonmget(): Unit {
        let client = redisClient.getOrThrow()

        let key1 = "doc1"
        let key2 = "doc2"
        let value1 = '{"a":1, "b": 2, "nested": {"a": 3}, "c": null}'
        let value2 = '{"a":4, "b": 5, "nested": {"a": 6}, "c": null}'

        try {
            client.jsonset(key1, "$", value1)
            client.jsonset(key2, "$", value2)
            var res = client.jsonmget([key1, key2], "$")
            var template = ArrayList<?String>()
            template.append("[{\"a\":1,\"b\":2,\"nested\":{\"a\":3},\"c\":null}]")
            template.append("[{\"a\":4,\"b\":5,\"nested\":{\"a\":6},\"c\":null}]")
            @Assert(template,res)

            res = client.jsonmget([key1, key2], "$..a")
            template = ArrayList<?String>()
            template.append("[1,3]")
            template.append("[4,6]")
            @Assert(template,res)

            var noneRes = client.jsonmget(["not exists", "not exists"], "$")
            template = ArrayList<?String>()
            template.append(None)
            template.append(None)
            @Assert(template,noneRes)

            noneRes = client.jsonmget([key1, "not exists"], "$")
            template = ArrayList<?String>()
            template.append("[{\"a\":1,\"b\":2,\"nested\":{\"a\":3},\"c\":null}]")
            template.append(None)
            @Assert(template,noneRes)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key1)
            TestUtils.deleteKey(client, key2)
        }
    }

    @TestCase
    public func testJsonArrAppend(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Noise-cancelling Bluetooth headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver"]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var resOk = client.jsonArrAppend(key, "$.colors", ['"blue"'])
            var template = ArrayList<?Int64>(1)
            template.append(3)
            @Assert(template,resOk)

            var resNone = client.jsonArrAppend("item:1", "$.name", ['"blue"'])
            var nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)
            @Assert(nonetemplate,resNone)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonArrIndex(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Noise-cancelling Bluetooth headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver","yellow","gold","blue"]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var resOk = client.jsonArrIndex(key, "$.colors", '"silver"')
            var template = ArrayList<?Int64>(1)
            template.append(1)
            @Assert(template,resOk)

            var neg = client.jsonArrIndex(key, "$.colors", '"red"')
            var ngtemplate = ArrayList<?Int64>(1)
            ngtemplate.append(-1)
            @Assert(ngtemplate,neg)

            var none = client.jsonArrIndex(key, "$.name", '"red"')
            var nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)
            @Assert(nonetemplate,none)

            resOk = client.jsonArrIndex(key, "$.colors", '"silver"', 1)
            template = ArrayList<?Int64>(1)
            template.append(1)
            @Assert(template,resOk)

            neg = client.jsonArrIndex(key, "$.colors", '"red"', 3)
            ngtemplate = ArrayList<?Int64>(1)
            ngtemplate.append(-1)
            @Assert(ngtemplate,neg)

            none = client.jsonArrIndex(key, "$.name", '"red"', 2)
            nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)

            resOk = client.jsonArrIndex(key, "$.colors", '"yellow"', 1, 3)
            template = ArrayList<?Int64>(1)
            template.append(2)
            @Assert(template,resOk)

            neg = client.jsonArrIndex(key, "$.colors", '"silver"', 3, 4)
            ngtemplate = ArrayList<?Int64>(1)
            ngtemplate.append(-1)
            @Assert(ngtemplate,neg)

            none = client.jsonArrIndex(key, "$.name", '"red"', 0, 4)
            nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)
            @Assert(nonetemplate,none)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonArrInsert(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Noise-cancelling Bluetooth headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver","yellow"]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var newSize = client.jsonArrInsert(key, "$.colors", 1, ['"red"'])
            var template = ArrayList<?Int64>(1)
            template.append(4)
            @Assert(template, newSize)

            newSize = client.jsonArrInsert(key, "$.colors", 2, ['"gray"', '"dark"'])
            template = ArrayList<?Int64>(1)
            template.append(6)
            @Assert(template, newSize)

            var none = client.jsonArrInsert(key, "$.name", 1, '"red"')
            var nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)
            @Assert(nonetemplate, none)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonArrLen(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Noise-cancelling Bluetooth headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver","yellow"]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var newSize = client.jsonArrLen(key, "$.colors")
            var template = ArrayList<?Int64>(1)
            template.append(3)
            @Assert(template, newSize)

            var none = client.jsonArrLen(key, "$.name")
            var nonetemplate = ArrayList<?Int64>(1)
            nonetemplate.append(None)
            @Assert(nonetemplate, none)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonArrPop(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Healthy headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver","yellow","red"],"max_level":[60,70,80]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var poped = client.jsonArrPop(key, "$.colors")
            var popTemplate = ArrayList<?String>(1)
            popTemplate.append('"red"')
            @Assert(popTemplate, poped)

            var newColors = client.jsonget(key, "$.colors")
            @Assert('[[\"black\",\"silver\",\"yellow\"]]', newColors)

            poped = client.jsonArrPop(key, "$.colors", 0)
            popTemplate = ArrayList<?String>(1)
            popTemplate.append('"black"')
            @Assert(popTemplate, poped)

            newColors = client.jsonget(key, "$.colors")
            @Assert('[[\"silver\",\"yellow\"]]', newColors)

            var none = client.jsonArrPop(key, "$.name")
            var nonetemplate = ArrayList<?String>(1)
            nonetemplate.append(None)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonArrTrim(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"name":"Healthy headphones","description":"Wireless Bluetooth headphones with noise-cancelling technology","connection":{"wireless":true,"type":"Bluetooth"},"price":99.98,"stock":25,"colors":["black","silver","yellow","red"],"max_level":[30,40,50,60,70,80,90,100,110,120]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var keeped = client.jsonArrTrim(key, "$.max_level", 4, 8)
            var keepTemplate = ArrayList<?Int64>(1)
            keepTemplate.append(5)
            @Assert(keepTemplate, keeped)

            var newMaxLevel = client.jsonget(key, "$.max_level")
            @Assert('[[70,80,90,100,110]]', newMaxLevel)

            var none = client.jsonArrTrim(key, "$.name", 2, 3)
            var nonetemplate = ArrayList<?String>(1)
            nonetemplate.append(None)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonClear(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"obj":{"a":1, "b":2}, "arr":[1,2,3], "str": "foo", "bool": true, "int": 42, "float": 3.14}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var counts = client.jsonClear(key, "$.*")
            @Assert(4, counts)

            var newJson = client.jsonget(key, "$")
            @Assert('[{\"obj\":{},\"arr\":[],\"str\":\"foo\",\"bool\":true,\"int\":0,\"float\":0}]', newJson)

            client.jsonset(key, "$", value)

            counts = client.jsonClear(key, "$.obj")
            @Assert(1, counts)

            newJson = client.jsonget(key, "$")
            @Assert('[{\"obj\":{},\"arr\":[1,2,3],\"str\":\"foo\",\"bool\":true,\"int\":42,\"float\":3.14}]', newJson)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonDebug(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"obj":{"a":1, "b":2}, "arr":[1,2,3], "str": "foo", "bool": true, "int": 42, "float": 3.14}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var t = client.jsonDebug(key, "$", JsonDebugParams().MEMORY())
            var template = ArrayList<Int64>(1)
            template.append(506)
            @Assert(template, t)

            t = client.jsonDebug(key, "$.arr", JsonDebugParams().MEMORY())
            template = ArrayList<Int64>(1)
            template.append(80)
            @Assert(template, t)

            t = client.jsonDebug(key, "$.not_exist", JsonDebugParams().MEMORY())
            template = ArrayList<Int64>(0)
            @Assert(template, t)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonDel(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a": 1, "nested": {"a": 2, "b": 3}}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var delCounts = client.jsonDel(key, "$..a")
            @Assert(2, delCounts)
            var newJson = client.jsonget(key)
            @Assert("{\"nested\":{\"b\":3}}", newJson)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonMerge(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":2}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var res = client.jsonMerge(key, "$.b", "8")
            @Assert("OK", res)
            var newJson = client.jsonget(key)
            @Assert("{\"a\":2,\"b\":8}", newJson)

            res = client.jsonMerge(key, "$.a", "3")
            @Assert("OK", res)
            newJson = client.jsonget(key)
            @Assert("{\"a\":3,\"b\":8}", newJson)

            res = client.jsonMerge(key, "$", '{"a":null}')
            @Assert("OK", res)
            newJson = client.jsonget(key)
            @Assert("{\"b\":8}", newJson)

            client.jsonset(key, "$", '{"a":[2,4,6,8]}')
            res = client.jsonMerge(key, "$.a", '[10,12]')
            @Assert("OK", res)
            newJson = client.jsonget(key)
            @Assert("{\"a\":[10,12]}", newJson)

            client.jsonset(key, "$", '{"f1": {"a":1}, "f2":{"a":2}}')
            res = client.jsonMerge(key, "$", '{"f1": null, "f2":{"a":3, "b":4}, "f3":[2,4,6]}')
            @Assert("OK", res)
            newJson = client.jsonget(key)
            @Assert("{\"f2\":{\"a\":3,\"b\":4},\"f3\":[2,4,6]}", newJson)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonNumIncrBy(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        var value = '{"a":"b","b":[{"a":2}, {"a":5}, {"a":"c"}]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, ".", value)

            // int64
            var res = client.jsonNumIncrBy(key, "$.a", 2)
            println(res)
            var listOfNillableInteger = ArrayList<?Int64>()
            listOfNillableInteger.append(None)
            @Assert(listOfNillableInteger, res)
            var newJson = client.jsonget(key)
            var data = newJson.getOrThrow()
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":2},{\"a\":5},{\"a\":\"c\"}]}', data)
            res = client.jsonNumIncrBy(key, "$..a", 2)
            listOfNillableInteger.clear()
            listOfNillableInteger.append(None)
            listOfNillableInteger.append(4)
            listOfNillableInteger.append(7)
            listOfNillableInteger.append(None)
            @Assert(listOfNillableInteger, res)
            newJson = client.jsonget(key)
            data = newJson.getOrThrow()
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":4},{\"a\":7},{\"a\":\"c\"}]}', data)
            res = client.jsonNumIncrBy(key, "$..x", 2)
            listOfNillableInteger.clear()
            @Assert(listOfNillableInteger, res)

            // float64
            value = '{"a":"b","b":[{"a":2.1}, {"a":5.2}, {"a":"c"}]}'
            client.jsonset(key, ".", value)
            var resDouble = client.jsonNumIncrBy(key, "$..a", 2.5)
            let listOfNillableDouble = ArrayList<?Float64>()
            listOfNillableDouble.append(None)
            listOfNillableDouble.append(4.6)
            listOfNillableDouble.append(7.7)
            listOfNillableDouble.append(None)
            @Assert(listOfNillableDouble, resDouble)
            newJson = client.jsonget(key)
            data = newJson.getOrThrow()
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":4.6},{\"a\":7.7},{\"a\":\"c\"}]}', data)
            resDouble = client.jsonNumIncrBy(key, "$..x", 2.5)
            listOfNillableDouble.clear()
            @Assert(listOfNillableDouble, resDouble)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonNumMultBy(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":"b","b":[{"a":2}, {"a":5}, {"a":"c"}]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            // int64
            var res = client.jsonNumMultBy(key, "$.a", 2)
            var listOfNillableInteger = ArrayList<?Int64>()
            listOfNillableInteger.append(None)
            @Assert(listOfNillableInteger, res)
            var newJson = client.jsonget(key)
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":2},{\"a\":5},{\"a\":\"c\"}]}', newJson.getOrThrow())

            res = client.jsonNumMultBy(key, "$..a", 2)
            listOfNillableInteger.clear()
            listOfNillableInteger.append(None)
            listOfNillableInteger.append(4)
            listOfNillableInteger.append(10)
            listOfNillableInteger.append(None)
            @Assert(listOfNillableInteger, res)
            newJson = client.jsonget(key)
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":4},{\"a\":10},{\"a\":\"c\"}]}', newJson.getOrThrow())

            // float64
            var resDouble = client.jsonNumMultBy(key, "$..a", 2.5)
            let listOfNillableDouble = ArrayList<?Float64>()
            listOfNillableDouble.append(None)
            listOfNillableDouble.append(10.0)
            listOfNillableDouble.append(25.0)
            listOfNillableDouble.append(None)
            @Assert(listOfNillableDouble, resDouble)
            newJson = client.jsonget(key)
            @Assert('{\"a\":\"b\",\"b\":[{\"a\":10.0},{\"a\":25.0},{\"a\":\"c\"}]}', newJson.getOrThrow())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonObjKeys(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":[3], "nested": {"a": {"b":2, "c": 1}}}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var res = client.jsonObjKeys(key)
            var template = ArrayList<String>()
            template.append("a")
            template.append("nested")
            @Assert(template, res)

            var arrayOfArrayRes = client.jsonObjKeys(key, "$")
            var arrayOfArray = ArrayList<?ArrayList<String>>()
            var data = ArrayList<String>()
            data.append("a")
            data.append("nested")
            arrayOfArray.append(data)
            @Assert(arrayOfArray, arrayOfArrayRes)

            arrayOfArrayRes = client.jsonObjKeys(key, "$.a")
            arrayOfArray = ArrayList<?ArrayList<String>>()
            arrayOfArray.append(None)
            @Assert(arrayOfArray, arrayOfArrayRes)

            arrayOfArrayRes = client.jsonObjKeys(key, "$..a")
            arrayOfArray = ArrayList<?ArrayList<String>>()
            arrayOfArray.append(None)
            let second = ArrayList<String>()
            second.append("b")
            second.append("c")
            arrayOfArray.append(second)
            @Assert(arrayOfArray, arrayOfArrayRes)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonObjLen(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":[3], "nested": {"a": {"b":2, "c": 1}}}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var s = client.jsonObjLen(key)
            var t: ?Int64 = 2
            @Assert(t, s)

            s = client.jsonObjLen("not_exist")
            t = None
            @Assert(t, s)

            var res = client.jsonObjLen(key, "$.a")
            var template = ArrayList<?Int64>()
            template = ArrayList<?Int64>()
            template.append(None)
            @Assert(template, res)

            res = client.jsonObjLen(key, "$..a")
            template = ArrayList<?Int64>()
            template.append(None)
            template.append(2)
            @Assert(template, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonStrAppend(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":"foo", "nested": {"a": "hello"}, "nested2": {"a": 31}}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var res = client.jsonStrAppend(key, '$..a', '"baz"')
            var template = ArrayList<?Int64>()
            template.append(6)
            template.append(8)
            template.append(None)
            @Assert(template, res)
            var newJson = client.jsonget(key)
            @Assert('{\"a\":\"foobaz\",\"nested\":{\"a\":\"hellobaz\"},\"nested2\":{\"a\":31}}', newJson)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonToggle(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"bool": true,"notbool":"1"}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var res = client.jsonToggle(key, '$.bool')
            var template = ArrayList<?Int64>()
            template.append(0)
            @Assert(template, res)
            var newJson = client.jsonget(key)
            @Assert('{\"bool\":false,\"notbool\":\"1\"}', newJson)

            res = client.jsonToggle(key, '$.not_exist')
            var empty = ArrayList<?Int64>()
            @Assert(empty, res)
            newJson = client.jsonget(key)
            @Assert('{\"bool\":false,\"notbool\":\"1\"}', newJson)

            res = client.jsonToggle(key, '$.notbool')
            template = ArrayList<?Int64>()
            template.append(None)
            @Assert(template, res)
            newJson = client.jsonget(key)
            @Assert('{\"bool\":false,\"notbool\":\"1\"}', newJson)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonType(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:1"
        let value = '{"a":2, "nested": {"a": true}, "foo": "bar"}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)

            var res = client.jsonType("not_exist", '$..foo')
            var noneTemplate = ArrayList<?ArrayList<String>>()
            noneTemplate.append(None)
            @Assert(noneTemplate, res)

            res = client.jsonType(key, '$..foo')
            var t = ArrayList<?ArrayList<String>>()
            var template = ArrayList<String>()
            template.append('string')
            t.append(template)
            @Assert(t, res)

            res = client.jsonType(key, '$..a')
            t = ArrayList<?ArrayList<String>>()
            template = ArrayList<String>()
            template.append('integer')
            template.append('boolean')
            t.append(template)
            @Assert(t, res)

            res = client.jsonType(key, '$..dummy')
            t = ArrayList<?ArrayList<String>>()
            template = ArrayList<String>()
            t.append(template)
            @Assert(t, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }

    @TestCase
    public func testJsonResp(): Unit {
        let client = redisClient.getOrThrow()

        let key = "item:2"
        let value = '{"name":"Wireless earbuds","description":"Wireless Bluetooth in-ear headphones","connection":{"wireless":true,"type":"Bluetooth"},"price":64.99,"stock":17,"colors":["black","white"], "max_level":[80, 100, 120]}'

        try {
            TestUtils.deleteKey(client, key)
            client.jsonset(key, "$", value)
            var template = """
1)  1) {
    2) "name"
    3) "Wireless earbuds"
    4) "description"
    5) "Wireless Bluetooth in-ear headphones"
    6) "connection"
    7) 1) {
       2) "wireless"
       3) true
       4) "type"
       5) "Bluetooth"
    8) "price"
    9) "64.990000"
   10) "stock"
   11) (integer) 17
   12) "colors"
   13) 1) [
       2) "black"
       3) "white"
   14) "max_level"
   15) 1) [
       2) (integer) 80
       3) (integer) 100
       4) (integer) 120
"""
            var res = client.jsonResp(key, '$')
            @Assert(template, res)

            template = """
 1) {
 2) "name"
 3) "Wireless earbuds"
 4) "description"
 5) "Wireless Bluetooth in-ear headphones"
 6) "connection"
 7) 1) {
    2) "wireless"
    3) true
    4) "type"
    5) "Bluetooth"
 8) "price"
 9) "64.990000"
10) "stock"
11) (integer) 17
12) "colors"
13) 1) [
    2) "black"
    3) "white"
14) "max_level"
15) 1) [
    2) (integer) 80
    3) (integer) 100
    4) (integer) 120
"""
            res = client.jsonResp(key)
            @Assert(template, res)
            template = """
1) "Wireless earbuds"
"""
            res = client.jsonResp(key, '$.name')
            @Assert(template, res)

            template = """
1) 1) {
   2) "wireless"
   3) true
   4) "type"
   5) "Bluetooth"
"""
            res = client.jsonResp(key, '$.connection')
            @Assert(template, res)

            template = """
(nil)
"""
            res = client.jsonResp("not_exist", '$.name')
            @Assert(template, res)

            template = """
(empty array)
"""
            res = client.jsonResp(key, '$.nam')
            @Assert(template, res)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            TestUtils.deleteKey(client, key)
        }
    }
}
