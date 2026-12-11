# Fiddler 抓包分析报告

> 文档编号：07 ｜ 版本：v1.0 ｜ 日期：2026-12-11 ｜ 作者：陈慧珊 ｜ 项目：mall 商城系统测试

| 项 | 内容 |
|---|---|
| 编写人 | 陈慧珊 |
| 日期 | 2026-12-06 |
| 被测系统 | mall 商城（admin 8080 / portal 8085） |
| 工具 | Fiddler Classic 5.x |

## 一、目的

1. 掌握接口抓包，能读出请求方法、URL、参数、状态码、耗时
2. 通过改包验证后端对参数的校验
3. 模拟异常响应与弱网，验证系统健壮性

## 二、抓包配置

| 配置项 | 设置 |
|---|---|
| HTTPS 解密 | Tools → Options → HTTPS：Capture HTTPS CONNECTs + Decrypt HTTPS traffic + Ignore server certificate errors |
| 根证书 | Actions → Trust Root Certificate |
| 代理 | 127.0.0.1:8888（curl 通过 HTTP_PROXY 使用） |
| 过滤 | 浏览器 F12 过滤 URL 输入 8080/8085；Fiddler 直接看 URL |

## 三、会话分析（8 个接口）

| # | 接口 | 方法 | 参数 | 状态码 | 耗时 | 大小 |
|---|---|---|---|---|---|---|
| 1 | /productCategory/list/withChildren | GET | 无 | 200 | 21ms | 7.42KB |
| 2 | /subject/listAll | GET | 无 | 200 | 197ms | 2.52KB |
| 3 | /product/updateInfo/26 | GET | 路径参数 26 | 200 | 17ms | 4.47KB |
| 4 | /brand/list | GET | pageNum / pageSize | 200 | 53ms | 1.43KB |
| 5 | /admin/login | POST | body JSON | 200 | 162ms | 736B |
| 6 | /cart/add | POST | body JSON | 200 | - | 455B |
| 7 | /order/generateConfirmOrder | POST | body 数组 | 200 | - | 957B |
| 8 | /order/generateOrder | POST | body JSON | 200 | 36ms | 455B |

**发现**：

- `/subject/listAll` 耗时 197ms，是主键查询（17ms）的约 11 倍，全量查询是性能热点
- 三种传参方式齐全：路径参数（/product/updateInfo/26）、URL 参数（/brand/list?pageNum=1）、请求体（/admin/login）

## 四、改包测试

### 案例 1：篡改请求参数（Before Requests）

| 项   | 内容                                               |
| --- | ------------------------------------------------ |
| 接口  | POST /sso/login?username=buyer01&password=123456 |
| 操作  | 断点命中后把密码改为 wron123                               |
| 结果  | {"code":404,"message":"用户名或密码错误"}                |
| 结论  | 后端按篡改后的密码校验，密码校验有效                               |

### 案例 2：篡改响应（After Responses）

| 项 | 内容 |
|---|---|
| 操作 | 把响应中的 "code":200 改为 500 |
| 结果 | 客户端收到 code:500，message 仍为"操作成功" |
| 结论 | 可模拟接口异常，验证前端异常处理 |

### 案例 3：模拟服务端 500（Choose Response）

| 项 | 内容 |
|---|---|
| 准备 | 自定义响应文件 {"code":500,"message":"系统繁忙，请稍后重试","data":null} |
| 操作 | 断点命中后点击 Choose Response... 选择该文件 |
| 结果 | 接口返回假 500，服务器未被调用 |
| 用途 | 不依赖后端即可测试异常分支 |

## 五、弱网测试

| 场景 | 5 次耗时（秒） | 平均 |
|---|---|---|
| 正常（走代理） | 0.035 / 0.027 / 0.044 / 0.051 / 0.046 | 约 40ms |
| Simulate Modem Speeds | 0.564 / 0.564 / 0.561 / 0.561 / 0.560 | 约 562ms |
| 差异 | — | 约 14 倍 |

**风险提示**：

1. 若前后端超时设置为 300ms，弱网下正常请求会被误判为失败
2. 弱网下需重点验证：加载提示是否出现、是否防重复提交、失败是否有重试
3. 移动端弱网场景更普遍，应纳入常规回归

## 六、结论

1. 通过 Fiddler 可完整捕获并分析接口请求，8 个接口均正常
2. 改包验证了后端密码校验有效，同时掌握异常响应模拟方法
3. 弱网下接口耗时约为正常网络的 14 倍，需关注超时与重试策略
4. 建议：对全量列表接口（/subject/listAll）做性能优化

## 七、附件

- 截图：抓包会话列表、改包前后对比、弱网耗时对比
- 相关记录：05-买家端接口测试记录.md


## 八、证据与截图清单

| # | 截图 | 说明 |
|---|---|---|
| 1 | Fiddler 会话列表 | 包含 8 个接口请求，显示状态码与耗时 |
| 2 | 登录请求详情 | Headers + Body，展示参数在 URL |
| 3 | 加购请求详情 | Body 为 JSON，展示 @RequestBody |
| 4 | 改包前后对比 | Before Requests 断点修改 quantity |
| 5 | 模拟 500 响应 | Choose Response 选 fake500.json |
| 6 | 弱网耗时对比 | 正常 40ms vs 限速 562ms |

**说明**：截图存放于 `assets/`，命名 `fiddler-01.png` ~ `fiddler-06.png`。
