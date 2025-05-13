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
public class FunctionCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>
    private let BROADCAST_READ_ONLY = "READONLY You can't write against a read only"

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    @TestCase
    public func testFunctionLoadAndDelete(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args[1] end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"

        try {
            client.functionFlush()
            var library_1 = client.functionLoad(functionCode)
            @Assert(library,library_1)
            var library_2 = client.functionLoadReplace(functionCode)
            @Assert(library,library_2)
            var status = client.functionDelete(library)
            @Assert("OK",status)
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFunctionFlush(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args[1] end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            var library_1 = client.functionLoad(functionCode)
            @Assert(library,library_1)
            client.functionFlush()
            var library_2 = client.functionLoad(functionCode)
            @Assert(library,library_2)
            client.functionFlush(FlushMode.ASYNC)
            var library_3 = client.functionLoad(functionCode)
            @Assert(library,library_3)
            client.functionFlush(FlushMode.SYNC)
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFunctionList(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "LUA"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args[1] end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            var libraryInfo = client.functionList()[0]
            if (let Some(v) <- libraryInfo.getLibraryName()) {
                @Assert(v,library)
            }
            if (let Some(v) <- libraryInfo.getEngine()) {
                @Assert(v,engine)
            }
            @Assert(libraryInfo.getFunctions().size,1)

            // check function info
            var map: HashMap<String, ?Any> = libraryInfo.getFunctions()[0]
            if (let Some(v) <- map.get("name").getOrThrow()) {
                if (let Some(vv) <- (v as String)) {
                    @Assert(vv,"myfunc")
                }
            }
            if (let None <- map.get("description").getOrThrow()) {
                @Assert(true)
            }
            if (let Some(v) <- map.get("flags").getOrThrow()) {
                if (let Some(vv) <- (v as ArrayList<Any>)) {
                    @Assert(vv.size,0)
                }
            }

            // check withcode
            var libraryInfo2 = client.functionListWithCode()[0]
            var map2: HashMap<String, ?Any> = libraryInfo2.getFunctions()[0]
            if (let Some(v) <- map2.get("name").getOrThrow()) {
                if (let Some(vv) <- (v as String)) {
                    @Assert(vv,"myfunc")
                }
            }
            if (let Some(v) <- libraryInfo2.getLibraryName()) {
                @Assert(v,library)
            }

            // check with libraryname
            var libraryInfo3 = client.functionList(library)[0]
            if (let Some(v) <- libraryInfo3.getLibraryName()) {
                @Assert(v,library)
            }

            // check with code and with libraryname
            var libraryInfo4 = client.functionListWithCode(library)[0]
            if (let Some(v) <- libraryInfo4.getLibraryName()) {
                @Assert(v,library)
            }
            if (let Some(v) <- libraryInfo4.getLibraryCode()) {
                @Assert(v,functionCode)
            }
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFunctionDumpRestore(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args[1] end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            var payload = client.functionDump()
            client.functionFlush()
            var status_1 = client.functionRestore(payload)
            @Assert("OK",status_1)
            client.functionFlush()
            var status_2 = client.functionRestore(payload, FunctionRestorePolicy.FLUSH)
            @Assert("OK",status_2)
            client.functionFlush()
            var status_3 = client.functionRestore(payload, FunctionRestorePolicy.APPEND)
            @Assert("OK",status_3)
            client.functionFlush()
            var status_4 = client.functionRestore(payload, FunctionRestorePolicy.REPLACE)
            @Assert("OK",status_4)
            client.functionFlush()
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFunctionStatsWithoutRunning(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args[1] end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            var stats: FunctionStats = client.functionStats()
            let runningScriptSize = stats.getRunningScript().size
            @Assert(runningScriptSize,0)
            let enginesSize = stats.getEngines().size
            @Assert(enginesSize,1)
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFunctionKillWithoutRunningFunction(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args)\n local a = 1 while true do a = a + 1 end \nend)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            try {
                client.functionKill()
                println("Should get NOTBUSY error.")
                @Assert(false)
            } catch (ex: RedisBroadcastException) {
                println("GET RedisException ${ex.message}")
                for ((k, v) in ex.getReplies()) {
                    if (v.startsWith("NOTBUSY No scripts in execution right now.")) {
                        @Assert(true)
                    }
                }
            }
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            if (ex.message.startsWith("NOTBUSY No scripts in execution right now.")) {
                @Assert(true)
            } else {
                @Assert(false)
            }
        }
    }

    @TestCase
    public func testFcall(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function('myfunc', function(keys, args) return args end)"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            var args = ArrayList<String>()
            args.add("hello")
            var result = client.fcall("myfunc", ArrayList<String>(), args).getOrThrow()
            if (let Some(result) <- (result as ArrayList<?Any>)) {
                if (let Some(v) <- (result[0].getOrThrow() as String)) {
                    @Assert(v,"hello")
                }
            }
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFcallReadonly(): Unit {
        let client = redisClient.getOrThrow()

        let engine = "Lua"
        let library = "mylib"
        let function = "redis.register_function{function_name='noop', callback=function() return 1 end, flags={ 'no-writes' }}"
        let functionCode = "#!${engine} name=${library} \n ${function}"
        try {
            client.functionFlush()
            client.functionLoad(functionCode)
            var result = client.fcallReadonly("noop", ArrayList<String>(), ArrayList<String>()).getOrThrow()
            if (let Some(result) <- (result as Int64)) {
                @Assert(result,1)
            }
        } catch (ex: RedisBroadcastException) {
            for ((k, v) in ex.getReplies()) {
                if (!v.startsWith(BROADCAST_READ_ONLY)) {
                    @Assert(false)
                }
            }
            @Assert(true)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }
}
