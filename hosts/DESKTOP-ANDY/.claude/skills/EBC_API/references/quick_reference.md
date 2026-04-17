# EBC API 快速参考

## API 端点

```
POST https://ebc.ejianlong.com/unify/data/queryDataValueTimeDivisionByIndexCodes
```

## 请求格式

```json
{
  "indexCodes": ["ID01722871", "ID01722872"],
  "sortOrder": 1,
  "beginTime": "2025-10-10",
  "endTime": "2025-10-11"
}
```

## 响应格式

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
    ]
  }
}
```

## 核心注意事项（必读）

| 注意事项 | 说明 |
|---------|------|
| **动态键名** | `data` 对象的键名是动态的，必须遍历 `response['data'].items()` |
| **日期格式** | 请求用 `YYYY-MM-DD`，响应返回 `YYYY/MM/DD HH:mm:ss` |
| **限流** | 每次请求间隔 0.5 秒 |
| **空值处理** | 使用 `item.get('dataValue', '')` 安全取值 |

## 快速代码模板

```python
from ebc_price_fetcher import EBCPriceFetcher

fetcher = EBCPriceFetcher(base_url="https://ebc.ejianlong.com")

# 查询数据
data = fetcher.fetch_price_data(
    index_codes=["ID01722871"],
    begin_time="2025-10-10",
    end_time="2025-10-10"
)

# 遍历动态键
for key, value in data.items():
    for item in value:
        print(item.index_code, item.data_value, item.publish_time)

# 保存
fetcher.save_to_json(data, "output.json")
fetcher.save_to_csv(data, "output.csv")
```
