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

package dish.controller

from silo_woods import silo.web.macros.*
from silo_seeds import silo.seeds.macros.Inject
import dish.redis.RedisClientProvider

@Rest["/rest_demo"]
public open class RedisServiceController {
    let provider: RedisClientProvider

    @Inject
    public init(provider: RedisClientProvider) {
        this.provider = provider
    }

    @Get["/getTest"]
    @QueryParameter[name ="key"]
    public func get(key: String): ?String {
        println("GET ${key}")
        let res = provider.getClient().get(key)
        println(res)
        return res
    }

    @Get["/setTest"]
    @QueryParameter[name ="key"]
    @QueryParameter[name ="value"]
    public func set(key: String, value: String): String {
        println("SET ${key} ${value}")
        let res = provider.getClient().set(key, value)
        println(res)
        return res
    }
}
