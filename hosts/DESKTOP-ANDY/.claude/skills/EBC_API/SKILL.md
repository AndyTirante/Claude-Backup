---
name: EBC_API
description: EBC（易建联大宗商品数据）API 数据采集工具。支持黑色系商品价格、供需存等指标查询，包含动态键名解析、日期格式转换、批量查询、限流处理等核心功能。用于从 EBC API 下载钢铁、矿石、煤焦等大宗商品数据。
compatibility:
    - Python
    - requests
    - SQLite
---

# EBC API 数据接口

## 概述

本 skill 用于调用 EBC（易建联大宗商品数据）API 下载黑色系大宗商品数据。支持价格、供需存等指标的查询，并保存到 SQLite 数据库或文件。

**核心项目**：`D:\0_QuantLab\1011_EBCDataDownload\`

---

## 一、安装与配置

### 1.1 环境要求

- Python 3.x
- `requests` 库
- 数据库可选（MySQL/SQLite）

### 1.2 配置文件

在项目目录下创建或编辑 `config.json`：

```json
{
  "ebc_api": {
    "base_url": "https://ebc.ejianlong.com",
    "timeout": 30,
    "retry_times": 3,
    "retry_delay": 5,
    "request_delay": 0.5
  },
  "index_codes": [
    "ID01722871",
    "ID01722872"
  ],
  "date_range": {
    "begin_date": "2025-09-01",
    "end_date": "2025-09-30",
    "use_current_date": false
  },
  "output": {
    "json_file": "output/ebc_price_data.json",
    "csv_file": "output/ebc_price_data.csv",
    "enable_json": true,
    "enable_csv": true
  }
}
```

### 1.3 配置参数说明

| 参数 | 说明 | 默认值 |
|--------|------|--------|
| `timeout` | 请求超时时间（秒） | 30 |
| `request_delay` | 请求间隔（秒） | 0.5 |
| `retry_times` | 重试次数 | 3 |
| `retry_delay` | 重试间隔（秒） | 5 |
| `use_current_date` | true=使用当前日期作为结束日期 | false |
| `enable_json`/`enable_csv` | 输出格式开关 | true |

---

## 二、API 基本信息

### 2.1 API 端点

```
POST {base_url}/unify/data/queryDataValueTimeDivisionByIndexCodes
```

**基础URL**: `https://ebc.ejianlong.com`

### 2.2 认证方式

请联系管理员获取 Token

---

## 三、请求与响应格式

### 3.1 请求参数

```json
{
  "indexCodes": ["ID01722871", "ID01722872"],
  "sortOrder": 1,
  "beginTime": "2025-10-10",
  "endTime": "2025-10-11"
}
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `indexCodes` | Array[String] | 是 | 指标代码列表 |
| `sortOrder` | Integer | 是 | 排序方式：`1`=降序（最新优先） |
| `beginTime` | String | 是 | 开始时间，格式 `YYYY-MM-DD` |
| `endTime` | String | 是 | 结束时间，格式 `YYYY-MM-DD` |

### 3.2 响应示例

```json
{
  "code": "200",
  "message": "success",
  "data": {
    "prices.1": [
      {
        "indexCode": "ID01722871",
        "dataValue": "3300",
        "publishTime": "2025/10/09 10:52:02"
      }
    ],
    "prices.2": [...]
  }
}
```

### 3.3 响应字段

| 字段 | 类型 | 说明 |
|------|------|------|
| `code` | String | 状态码 `"200"` = 成功 |
| `message` | String | 状态消息 |
| `data` | Object | **重要**：动态键名 |
| `data[].indexCode` | String | 指标代码 |
| `data[].dataValue` | String | 数据值（字符串类型） |
| `data[].publishTime` | String | 发布时间，格式 `YYYY/MM/DD HH:mm:ss` |

---

## 四、核心注意事项

### 4.1 动态键名解析（最重要）

**问题**: API返回的 `data` 对象键名是动态的（如 `prices.1`, `prices.2`...），无法用固定键名访问

**错误写法**:
```python
data = response['data']['prices']  # 会报错！
```

**正确写法 - 遍历所有键值对**:
```python
for key, value in response['data'].items():
    if isinstance(value, list):
        for item in value:
            index_code = item.get('indexCode', '')
            data_value = item.get('dataValue', '')
            publish_time = item.get('publishTime', '')
```

**参考代码**: `ebc_price_fetcher.py` 的 `_parse_price_data()` 方法

### 4.2 日期格式转换

**API返回**: `YYYY/MM/DD HH:mm:ss`
**内部使用**: `YYYY-MM-DD`

```python
def _format_publish_time(self, publish_time: str) -> str:
    """将 '2025/10/09 10:52:02' 转为: '2025-10-09 10:52:02'"""
    return publish_time.replace('/', '-')
```

**注意**:
- 请求使用 ISO 格式 (`YYYY-MM-DD`)
- 响应需转换后方可存储

### 4.3 空值安全处理

- `dataValue` 可能为空字符串
- 使用 `item.get('dataValue', '')` 安全取值

### 4.4 长时间范围查询（推荐逐日查询）

**建议**: 逐日查询 + 延迟策略

```python
price_data = fetcher.fetch_price_data_by_date_range(
    index_codes=index_codes,
    begin_date="2025-09-01",
    end_date="2025-09-30",
    delay_seconds=0.5  # API限流
)
```

**理由**:
- 避免单次请求数据量过大
- 降低超时概率
- 符合API限流要求

### 4.5 API限流处理

**建议**: 每次请求间隔 0.5 秒

```json
{
  "ebc_api": {
    "request_delay": 0.5
  }
}
```

### 4.6 会话重用

使用 `requests.Session()` 连接复用：

```python
self.session = requests.Session()
self.session.headers.update({
    'Content-Type': 'application/json'
})
```

**好处**: 复用TCP连接、自动管理Cookie、提升请求效率

---

## 五、代码使用示例

### 5.1 基础用法

```python
from ebc_price_fetcher import EBCPriceFetcher, load_index_codes_from_list

# 1. 初始化
fetcher = EBCPriceFetcher(
    base_url="https://ebc.ejianlong.com",
    timeout=30
)

# 2. 指定指标
index_codes = load_index_codes_from_list(["ID01722871", "ID01722872"])

# 3. 查询数据
price_data = fetcher.fetch_price_data(
    index_codes=index_codes,
    begin_time="2025-10-10",
    end_time="2025-10-10"
)

# 4. 保存
fetcher.save_to_json(price_data, "output/prices.json")
fetcher.save_to_csv(price_data, "output/prices.csv")
```

### 5.2 批量范围查询

```python
price_data = fetcher.fetch_price_data_by_date_range(
    index_codes=index_codes,
    begin_date="2025-09-01",
    end_date="2025-09-30",
    delay_seconds=0.5
)
```

### 5.3 运行测试

```bash
python Test.py
```

---

## 六、数据结构

### 6.1 PriceData 数据类

```python
@dataclass
class PriceData:
    index_code: str      # 指标代码
    data_value: str      # 数据值
    publish_time: str    # 发布时间（YYYY-MM-DD HH:mm:ss）
```

### 6.2 返回值结构

```python
Dict[str, List[PriceData]]
# {
#   "ID01722871": [PriceData(...), ...],
#   "ID01722872": [PriceData(...), ...]
# }
```

---

## 七、输出格式

### 7.1 JSON 格式

```json
{
  "ID01722871": [
    {
      "indexCode": "ID01722871",
      "dataValue": "3300",
      "publishTime": "2025-10-09 10:52:02"
    }
  ]
}
```

### 7.2 CSV 格式

```csv
指标代码,数据值,发布时间
ID01722871,3300,2025-10-09 10:52:02
ID01722872,3350,2025-10-09 11:30:15
```

---

## 八、常见问题

详见 `references/error_handling.md`

---

## 九、相关文件

| 文件 | 说明 |
|------|------|
| `ebc_price_fetcher.py` | 核心数据获取器 |
| `Test.py` | 测试脚本 |
| `config.json` | 配置文件 |
| `docs/EBC_API_Reference.md` | API参考文档 |

---

## 十、经验总结

### 推荐做法

1. **使用配置文件**: 善用 `config.json` 配置管理
2. **批量范围查询**: 推荐逐日循环
3. **设置合理超时**: 应对网络波动
4. **开启日志记录**: 便于问题追踪
5. **使用 Session 复用**: 提升连接效率
6. **保存原始格式**: JSON + CSV 双输出

### 已废弃做法

1. ~~使用固定键名~~
2. ~~忽略日期格式~~
3. ~~一次性大数据量~~
4. ~~忽略空值处理~~
5. ~~每次请求新建连接~~
