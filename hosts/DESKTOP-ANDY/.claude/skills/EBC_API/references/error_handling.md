# EBC API 错误处理与排查

## 常见错误类型

| 错误类型 | 原因 | 解决方案 |
|---------|------|---------|
| `requests.exceptions.Timeout` | 请求超时 | 增大 `timeout` 参数 |
| `code != '200'` | API返回错误 | 检查指标代码和网络 |
| 数据为空 | 查询时间无数据 | 更换日期范围重试 |
| 限流 (429) | 请求过于频繁 | 增加 `request_delay` |
| 连接错误 | 网络问题 | 检查网络连接 |

## 排查步骤

### 步骤1：检查配置文件

```json
{
  "ebc_api": {
    "base_url": "https://ebc.ejianlong.com",
    "timeout": 30,
    "request_delay": 0.5
  }
}
```

### 步骤2：开启调试日志

```python
import logging

# 信息级别
logging.basicConfig(level=logging.INFO)

# 调试级别（查看完整请求/响应）
logging.basicConfig(level=logging.DEBUG)
```

### 步骤3：检查响应状态

```python
result_json = response.json()
if result_json.get('code') != '200':
    logger.error(f"API返回错误: {result_json.get('message')}")
```

### 步骤4：逐日排查

```python
# 逐日查询定位问题日期
for date in date_range:
    try:
        data = fetcher.fetch_price_data(
            index_codes=index_codes,
            begin_time=date,
            end_time=date
        )
    except Exception as e:
        logger.error(f"查询 {date} 数据失败: {e}")
```

## 日志建议

```python
logger.error(f"API返回错误: {result_json.get('message')}")
logger.warning("API请求限流")
logger.error(f"查询 {date_str} 数据失败: {e}")
```

## 性能优化建议

1. 调整 `request_delay` 参数（建议 0.5 秒）
2. 使用 `fetch_price_data_by_date_range()` 批量查询
3. 并行处理多指标查询

## 数据清洗建议

1. 过滤 `publishTime` 为空的记录
2. 批量 CSV 输出时使用 `utf-8-sig` 编码
3. 写入 JSON 时使用 `ensure_ascii=False`
