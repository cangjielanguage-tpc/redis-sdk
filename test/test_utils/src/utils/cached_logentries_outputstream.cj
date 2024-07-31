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

internal import std.io.OutputStream
internal import std.collection.ArrayList
internal import std.sync.ReentrantMutex

/**
 * 缓存日志信息的OutputStream
 */
public class CachedLogEntriesOutputStream <: OutputStream {
    private let delegate: OutputStream

    /**
     * 缓存打印到日志中的消息
     */
    private let logEntries: ArrayList<String>

    private let mutex = ReentrantMutex()

    public init(out: OutputStream) {
        this.delegate = out
        this.logEntries = ArrayList<String>(1024)
    }

    public func write(buffer: Array<Byte>) {
        delegate.write(buffer)
        let message = String.fromUtf8(buffer)
        synchronized(mutex) {
            logEntries.append(message)
        }
    }

    /**
     * 查找是否有指定的日志
     */
    public func hasLogEntry(mark: String): Bool {
        synchronized(mutex) {
            for (entry in logEntries) {
                if (entry.contains(mark)) {
                    return true
                }
            }
        }
        return false
    }

    public func clear() {
        synchronized(mutex) {
            logEntries.clear()
        }
    }

    public func flush() {
        delegate.flush()
    }
}
