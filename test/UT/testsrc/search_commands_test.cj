/**
 * Copyright 2026 Beijing Baolande Software Corporation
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
import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet

@Test
public class SearchCommandsTest {
    private var redisClient: ?UnifiedRedisClient = None<UnifiedRedisClient>

    @BeforeAll
    protected func beforeAll(): Unit {
        redisClient = TestUtils.getUnifiedRedisClient()
    }

    private func dropIndexIfExists(client: UnifiedRedisClient, index: String): Unit {
        try {
            println("FT.DROPINDEX ${index}")
            client.ftDropIndex(index)
        } catch (ex: Exception) {
            println("drop index ${index} failed (ignored): ${ex.message}")
        }
    }

    /**
     * 索引创建后是异步扫描的，轮询等待搜索到期望数量的文档
     */
    private func waitForSearchTotal(client: UnifiedRedisClient, index: String, query: String, expectedTotal: Int64): SearchResult {
        var result = client.ftSearch(index, query)
        var retry = 0
        while (result.getTotalResults() < expectedTotal && retry < 50) {
            sleep(100 * Duration.millisecond)
            result = client.ftSearch(index, query)
            retry++
        }
        return result
    }

    private func setupHashDocs(client: UnifiedRedisClient, index: String, prefix: String): Unit {
        dropIndexIfExists(client, index)
        TestUtils.deleteKey(client, "${prefix}1")
        TestUtils.deleteKey(client, "${prefix}2")
        TestUtils.deleteKey(client, "${prefix}3")

        var res = client.ftCreate(
            index,
            SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
            [
                SearchSchemaField.text("title").sortable(),
                SearchSchemaField.text("body"),
                SearchSchemaField.numeric("price").sortable(),
                SearchSchemaField.tag("category").sortable()
            ]
        )
        @Assert("OK", res)

        client.hset("${prefix}1", "title", "hello world")
        client.hset("${prefix}1", "body", "this is a simple hello world document")
        client.hset("${prefix}1", "price", "10")
        client.hset("${prefix}1", "category", "news")

        client.hset("${prefix}2", "title", "hello redis")
        client.hset("${prefix}2", "body", "redis search and query engine")
        client.hset("${prefix}2", "price", "20")
        client.hset("${prefix}2", "category", "tech")

        client.hset("${prefix}3", "title", "redis stack")
        client.hset("${prefix}3", "body", "hello from redis stack")
        client.hset("${prefix}3", "price", "30")
        client.hset("${prefix}3", "category", "tech")
    }

    @TestCase
    public func testFtCreateAndSearch(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:create"
        let prefix = "ft:doc:create:"
        try {
            setupHashDocs(client, index, prefix)

            var result = waitForSearchTotal(client, index, "*", 3)
            @Assert(3, result.getTotalResults())

            // 全文检索 title 中的 hello
            result = client.ftSearch(index, "@title:hello")
            @Assert(2, result.getTotalResults())

            var foundDoc1 = false
            for (doc in result.getDocuments()) {
                if (doc.getId() == "${prefix}1") {
                    foundDoc1 = true
                    @Assert(Some("hello world"), doc.getProperty("title"))
                    @Assert(Some("news"), doc.getProperty("category"))
                }
            }
            @Assert(true, foundDoc1)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtSearchParams(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:params"
        let prefix = "ft:doc:params:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // NOCONTENT 只返回文档ID
            var result = client.ftSearch(index, "*", SearchParams().noContent())
            @Assert(3, result.getTotalResults())
            for (doc in result.getDocuments()) {
                @Assert(true, doc.getProperties().isEmpty())
            }

            // WITHSCORES 返回评分（三个文档的 title 或 body 均含 hello）
            result = client.ftSearch(index, "hello", SearchParams().withScores())
            @Assert(3, result.getTotalResults())
            for (doc in result.getDocuments()) {
                @Assert(true, doc.getScore().isSome())
            }

            // LIMIT 分页
            result = client.ftSearch(index, "*", SearchParams().sortBy("price", true).limit(0, 2))
            @Assert(3, result.getTotalResults())
            @Assert(2, result.getDocuments().size)

            // SORTBY price DESC
            result = client.ftSearch(index, "*", SearchParams().sortBy("price", false))
            @Assert(3, result.getDocuments().size)
            @Assert("${prefix}3", result.getDocuments()[0].getId())

            // FILTER 数值过滤
            result = client.ftSearch(index, "*", SearchParams().filter("price", 15.0, 35.0))
            @Assert(2, result.getTotalResults())

            // RETURN 指定返回字段
            result = client.ftSearch(index, "*", SearchParams().returnFields(["title"]))
            for (doc in result.getDocuments()) {
                @Assert(1, doc.getProperties().size)
                @Assert(true, doc.getProperty("title").isSome())
                @Assert(true, doc.getProperty("body").isNone())
            }

            // RETURN identifier AS property
            result = client.ftSearch(index, "*", SearchParams().returnField("title", "headline"))
            for (doc in result.getDocuments()) {
                @Assert(true, doc.getProperty("headline").isSome())
            }

            // INFIELDS 限定查询字段（body 含 hello 的为 doc1 和 doc3）
            result = client.ftSearch(index, "hello", SearchParams().inFields(["body"]))
            @Assert(2, result.getTotalResults())

            // INKEYS 限定key
            result = client.ftSearch(index, "hello", SearchParams().inKeys(["${prefix}1"]))
            @Assert(1, result.getTotalResults())

            // PARAMS + DIALECT
            result = client.ftSearch(
                index,
                "@price:[$min $max]",
                SearchParams().addParam("min", "10").addParam("max", "20").dialect(2)
            )
            @Assert(2, result.getTotalResults())

            // HIGHLIGHT
            result = client.ftSearch(
                index,
                "@body:hello",
                SearchParams().highlight(SearchHighlightParams().fields(["body"]).tags("<b>", "</b>"))
            )
            @Assert(2, result.getTotalResults())
            for (doc in result.getDocuments()) {
                let body = doc.getProperty("body").getOrThrow()
                @Assert(true, body.contains("<b>hello</b>"))
            }

            // SUMMARIZE
            result = client.ftSearch(
                index,
                "@body:hello",
                SearchParams().summarize(SearchSummarizeParams().fields(["body"]).frags(1).len(20).separator(" "))
            )
            @Assert(2, result.getTotalResults())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtCreateOnJson(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:json"
        let prefix = "ft:doc:json:"
        try {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.JSON).prefix([prefix]),
                [
                    SearchSchemaField("$.title", SearchSchemaFieldType.TEXT).alias("title"),
                    SearchSchemaField("$.price", SearchSchemaFieldType.NUMERIC).alias("price").sortable()
                ]
            )
            @Assert("OK", res)

            client.jsonset("${prefix}1", "$", '{"title":"hello json","price":100}')
            client.jsonset("${prefix}2", "$", '{"title":"json search","price":200}')

            var result = waitForSearchTotal(client, index, "*", 2)
            @Assert(2, result.getTotalResults())

            result = client.ftSearch(index, "@title:hello")
            @Assert(1, result.getTotalResults())
            let doc = result.getDocuments()[0]
            @Assert("${prefix}1", doc.getId())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
        }
    }

    @TestCase
    public func testFtAggregate(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:agg"
        let prefix = "ft:doc:agg:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // GROUPBY + REDUCE + SORTBY
            var result = client.ftAggregate(
                index,
                "*",
                AggregateParams()
                    .groupBy(AggregateGroup(["@category"], [AggregateReducer.count().alias("cnt")]))
                    .sortBy([("@cnt", false)])
            )
            @Assert(2, result.getRows().size)
            let firstRow = result.getRows()[0]
            @Assert(Some("tech"), firstRow.get("category").getOrThrow())
            @Assert(Some("2"), firstRow.get("cnt").getOrThrow())

            // APPLY + FILTER
            result = client.ftAggregate(
                index,
                "*",
                AggregateParams()
                    .load(["@price"])
                    .apply("upper(@price)", "price_upper")
                    .filter("@price >= 15")
            )
            @Assert(2, result.getRows().size)

            // LIMIT
            result = client.ftAggregate(index, "*", AggregateParams().load(["@title"]).limit(0, 2))
            @Assert(2, result.getRows().size)

            // REDUCE SUM
            result = client.ftAggregate(
                index,
                "*",
                AggregateParams().groupBy(
                    AggregateGroup(["@category"], [AggregateReducer.sum("@price").alias("total_price")])
                )
            )
            @Assert(2, result.getRows().size)
            for (row in result.getRows()) {
                if (row.get("category").getOrThrow() == Some("news")) {
                    @Assert(Some("10"), row.get("total_price").getOrThrow())
                }
                if (row.get("category").getOrThrow() == Some("tech")) {
                    @Assert(Some("50"), row.get("total_price").getOrThrow())
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtCursor(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:cursor"
        let prefix = "ft:doc:cursor:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // 带游标的聚合，每批读取 2 条
            var result = client.ftAggregate(index, "*", AggregateParams().load(["@title"]).withCursor(2))
            @Assert(2, result.getRows().size)
            var cursorId = result.getCursorId()
            @Assert(true, cursorId != 0)

            // 继续读取直到游标耗尽
            var totalRead = result.getRows().size
            var rounds = 0
            while (cursorId != 0 && rounds < 10) {
                result = client.ftCursorRead(index, cursorId, 2)
                totalRead += result.getRows().size
                cursorId = result.getCursorId()
                rounds++
            }
            @Assert(3, totalRead)

            // 新建游标后主动删除
            result = client.ftAggregate(index, "*", AggregateParams().load(["@title"]).withCursor(2))
            cursorId = result.getCursorId()
            @Assert(true, cursorId != 0)
            var delRes = client.ftCursorDel(index, cursorId)
            @Assert("OK", delRes)

            // 删除后再读取应报错
            var errorCaught = false
            try {
                client.ftCursorRead(index, cursorId)
            } catch (ex: RedisException) {
                println("expected error for reading deleted cursor: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtAlias(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:alias"
        let prefix = "ft:doc:alias:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // 添加别名
            var res = client.ftAliasAdd("ft:alias:1", index)
            @Assert("OK", res)

            // 通过别名搜索
            var result = client.ftSearch("ft:alias:1", "*")
            @Assert(3, result.getTotalResults())

            // 重复添加相同别名报错
            var errorCaught = false
            try {
                client.ftAliasAdd("ft:alias:1", index)
            } catch (ex: RedisException) {
                println("expected error for duplicate alias: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // 更新别名指向
            res = client.ftAliasUpdate("ft:alias:2", index)
            @Assert("OK", res)
            result = client.ftSearch("ft:alias:2", "*")
            @Assert(3, result.getTotalResults())

            // 删除别名
            res = client.ftAliasDel("ft:alias:1")
            @Assert("OK", res)
            res = client.ftAliasDel("ft:alias:2")
            @Assert("OK", res)

            // 删除后别名不可用
            errorCaught = false
            try {
                client.ftSearch("ft:alias:1", "*")
            } catch (ex: RedisException) {
                println("expected error for searching deleted alias: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            try {
                client.ftAliasDel("ft:alias:1")
            } catch (ex: Exception) {
            }
            try {
                client.ftAliasDel("ft:alias:2")
            } catch (ex: Exception) {
            }
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtAlter(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:alter"
        let prefix = "ft:doc:alter:"
        try {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                [SearchSchemaField.text("title")]
            )
            @Assert("OK", res)

            // 添加新字段
            res = client.ftAlter(index, [SearchSchemaField.numeric("price").sortable()])
            @Assert("OK", res)

            // 通过 FT.INFO 验证字段数量
            var info = client.ftInfo(index)
            var attributes = (info.get("attributes").getOrThrow() as ArrayList<Any>).getOrThrow()
            @Assert(2, attributes.size)

            // 新字段可以被索引和搜索
            client.hset("${prefix}1", "title", "hello alter")
            client.hset("${prefix}1", "price", "99")
            var result = waitForSearchTotal(client, index, "@price:[90 100]", 1)
            @Assert(1, result.getTotalResults())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
        }
    }

    @TestCase
    public func testFtConfig(): Unit {
        let client = redisClient.getOrThrow()
        try {
            // 获取原始 TIMEOUT 值
            var config = client.ftConfigGet("TIMEOUT")
            @Assert(true, config.contains("TIMEOUT"))
            var originalTimeout = config.get("TIMEOUT").getOrThrow()
            println("original TIMEOUT: ${originalTimeout}")

            // 设置新值
            var res = client.ftConfigSet("TIMEOUT", "421")
            @Assert("OK", res)

            // 验证新值
            config = client.ftConfigGet("TIMEOUT")
            @Assert(Some("421"), config.get("TIMEOUT").getOrThrow())

            // 恢复原值
            if (let Some(original) <- originalTimeout) {
                client.ftConfigSet("TIMEOUT", original)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFtDict(): Unit {
        let client = redisClient.getOrThrow()
        let dict = "ft:dict:1"
        try {
            // 添加词项
            var added = client.ftDictAdd(dict, ["foo", "bar", "hello world"])
            @Assert(3, added)

            // 重复添加返回 0
            added = client.ftDictAdd(dict, ["foo"])
            @Assert(0, added)

            // 导出字典
            var terms = client.ftDictDump(dict)
            @Assert(3, terms.size)
            @Assert(true, terms.contains("foo"))
            @Assert(true, terms.contains("bar"))
            @Assert(true, terms.contains("hello world"))

            // 删除词项
            var deleted = client.ftDictDel(dict, ["foo", "bar"])
            @Assert(2, deleted)

            terms = client.ftDictDump(dict)
            @Assert(1, terms.size)
            @Assert(true, terms.contains("hello world"))

            // 清理
            client.ftDictDel(dict, ["hello world"])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFtDropIndex(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:drop"
        let prefix = "ft:doc:drop:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // 不带 DD 删除索引，文档保留
            var res = client.ftDropIndex(index)
            @Assert("OK", res)
            @Assert(true, client.exists("${prefix}1"))

            // 删除后索引不可用
            var errorCaught = false
            try {
                client.ftSearch(index, "*")
            } catch (ex: RedisException) {
                println("expected error for searching dropped index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // 重建并带 DD 删除，文档一并删除
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)
            res = client.ftDropIndex(index, true)
            @Assert("OK", res)
            @Assert(false, client.exists("${prefix}1"))

            // 删除不存在的索引报错
            errorCaught = false
            try {
                client.ftDropIndex(index)
            } catch (ex: RedisException) {
                println("expected error for dropping non-existent index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtExplain(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:explain"
        let prefix = "ft:doc:explain:"
        try {
            setupHashDocs(client, index, prefix)

            var plan = client.ftExplain(index, "@title:hello")
            println(plan)
            @Assert(true, plan.contains("hello"))

            plan = client.ftExplain(index, "@title:(hello world)|@category:{tech}")
            println(plan)
            @Assert(true, plan.contains("UNION") || plan.contains("INTERSECT"))

            // 带 DIALECT
            plan = client.ftExplain(index, "@price:[10 20]", 2)
            println(plan)
            @Assert(true, plan.contains("NUMERIC"))

            // FT.EXPLAINCLI 返回多行
            var lines = client.ftExplainCli(index, "@title:hello")
            @Assert(true, lines.size > 0)

            lines = client.ftExplainCli(index, "@price:[10 20]", 2)
            @Assert(true, lines.size > 0)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtInfo(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:info"
        let prefix = "ft:doc:info:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            var info = client.ftInfo(index)
            @Assert(true, info.contains("index_name"))
            @Assert(true, info.contains("attributes"))
            @Assert(true, info.contains("num_docs"))

            var attributes = (info.get("attributes").getOrThrow() as ArrayList<Any>).getOrThrow()
            @Assert(4, attributes.size)

            // 不存在的索引报错
            var errorCaught = false
            try {
                client.ftInfo("ft:idx:info:notexist")
            } catch (ex: RedisException) {
                println("expected error for FT.INFO on non-existent index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtProfile(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:profile"
        let prefix = "ft:doc:profile:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            // SEARCH 类型的 profile
            var result = client.ftProfile(index, SearchProfileType.SEARCH, "@title:hello")
            @Assert(true, result.getResults().isSome())
            @Assert(true, !result.getProfile().isEmpty())

            // AGGREGATE 类型的 profile
            result = client.ftProfile(index, SearchProfileType.AGGREGATE, "*")
            @Assert(true, result.getResults().isSome())
            @Assert(true, !result.getProfile().isEmpty())

            // LIMITED 模式
            result = client.ftProfile(index, SearchProfileType.SEARCH, "@title:hello", true)
            @Assert(true, result.getResults().isSome())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtSpellCheck(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:spell"
        let prefix = "ft:doc:spell:"
        try {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                [SearchSchemaField.text("body")]
            )
            @Assert("OK", res)

            client.hset("${prefix}1", "body", "hello world")
            client.hset("${prefix}2", "body", "hello everyone")

            waitForSearchTotal(client, index, "hello", 2)

            // 拼写纠错: "held" -> "hello"
            var results = client.ftSpellCheck(index, "held", SpellCheckParams().distance(2))
            @Assert(1, results.size)
            var found = false
            for (item in results) {
                if (item.getTerm() == "held") {
                    for ((score, suggestion) in item.getSuggestions()) {
                        println("suggestion: ${suggestion}, score: ${score}")
                        if (suggestion == "hello") {
                            found = true
                        }
                    }
                }
            }
            @Assert(true, found)

            // 自定义字典: 将 held 加入字典后，held 本身也会作为"正确拼写"出现在建议中（score 为 0）
            client.ftDictAdd("ft:spell:dict", ["held"])
            results = client.ftSpellCheck(index, "held", SpellCheckParams().distance(2).includeTerm("ft:spell:dict"))
            @Assert(1, results.size)
            var foundHeld = false
            for (item in results) {
                if (item.getTerm() == "held") {
                    for ((score, suggestion) in item.getSuggestions()) {
                        println("suggestion with dict: ${suggestion}, score: ${score}")
                        if (suggestion == "held") {
                            foundHeld = true
                        }
                    }
                }
            }
            @Assert(true, foundHeld)
            client.ftDictDel("ft:spell:dict", ["held"])
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
        }
    }

    @TestCase
    public func testFtSynonym(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:syn"
        let prefix = "ft:doc:syn:"
        try {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                [SearchSchemaField.text("body")]
            )
            @Assert("OK", res)

            // 更新同义词组
            res = client.ftSynUpdate(index, "syngrp1", ["hello", "hi", "greetings"])
            @Assert("OK", res)

            // 导出同义词
            var synonyms = client.ftSynDump(index)
            @Assert(true, synonyms.contains("hello"))
            @Assert(true, synonyms.contains("hi"))
            @Assert(true, synonyms.contains("greetings"))
            @Assert(true, synonyms.get("hello").getOrThrow().contains("syngrp1"))

            // 使用同义词搜索: 搜 hi 能命中 hello 文档
            client.hset("${prefix}1", "body", "hello world")
            var result = waitForSearchTotal(client, index, "hello", 1)
            @Assert(1, result.getTotalResults())

            result = client.ftSearch(index, "hi")
            @Assert(1, result.getTotalResults())
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
        }
    }

    @TestCase
    public func testFtTagVals(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:tagvals"
        let prefix = "ft:doc:tagvals:"
        try {
            setupHashDocs(client, index, prefix)
            waitForSearchTotal(client, index, "*", 3)

            var tagVals = client.ftTagVals(index, "category")
            @Assert(2, tagVals.size)
            @Assert(true, tagVals.contains("news"))
            @Assert(true, tagVals.contains("tech"))

            // 非 TAG 字段报错
            var errorCaught = false
            try {
                client.ftTagVals(index, "title")
            } catch (ex: RedisException) {
                println("expected error for FT.TAGVALS on non-tag field: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
            TestUtils.deleteKey(client, "${prefix}1")
            TestUtils.deleteKey(client, "${prefix}2")
            TestUtils.deleteKey(client, "${prefix}3")
        }
    }

    @TestCase
    public func testFtList(): Unit {
        let client = redisClient.getOrThrow()
        let index = "ft:idx:list"
        let prefix = "ft:doc:list:"
        try {
            dropIndexIfExists(client, index)

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                [SearchSchemaField.text("title")]
            )
            @Assert("OK", res)

            var indexes = client.ftList()
            @Assert(true, indexes.contains(index))

            dropIndexIfExists(client, index)
            indexes = client.ftList()
            @Assert(false, indexes.contains(index))
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
        }
    }

    @TestCase
    public func testFtSearchNotExistIndex(): Unit {
        let client = redisClient.getOrThrow()
        try {
            // FT.SEARCH 作用于不存在的索引应抛出 RedisException
            var errorCaught = false
            try {
                client.ftSearch("ft:idx:notexist", "*")
            } catch (ex: RedisException) {
                println("expected error for FT.SEARCH on non-existent index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // FT.AGGREGATE 作用于不存在的索引应抛出 RedisException
            errorCaught = false
            try {
                client.ftAggregate("ft:idx:notexist", "*")
            } catch (ex: RedisException) {
                println("expected error for FT.AGGREGATE on non-existent index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)

            // FT.EXPLAIN 作用于不存在的索引应抛出 RedisException
            errorCaught = false
            try {
                client.ftExplain("ft:idx:notexist", "*")
            } catch (ex: RedisException) {
                println("expected error for FT.EXPLAIN on non-existent index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    public func testFtCreateDuplicateIndex(): Unit {        let client = redisClient.getOrThrow()
        let index = "ft:idx:dup"
        let prefix = "ft:doc:dup:"
        try {
            dropIndexIfExists(client, index)

            var res = client.ftCreate(
                index,
                SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                [SearchSchemaField.text("title")]
            )
            @Assert("OK", res)

            // 重复创建相同索引报错
            var errorCaught = false
            try {
                client.ftCreate(
                    index,
                    SearchCreateParams().on(SearchIndexDataType.HASH).prefix([prefix]),
                    [SearchSchemaField.text("title")]
                )
            } catch (ex: RedisException) {
                println("expected error for duplicate index: ${ex.message}")
                errorCaught = true
            }
            @Assert(true, errorCaught)
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        } finally {
            dropIndexIfExists(client, index)
        }
    }
}
