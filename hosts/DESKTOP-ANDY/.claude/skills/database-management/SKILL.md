---
name: database-management
description: 数据库管理 + Excel数据读取 - 期货期权数据系统。管理 Quant_Data_Base.db 和 position_data.db，查询数据库结构、指标、数据覆盖、衍生指标（PCR、净多头比例等）。同时支持读取【每日更新】0830 现货价格价差.xlsx、0930 成本利润跟踪（钢联）、0800 SMM钢材价格成本利润出口 等 Excel 数据源，解析 Sheet1长表/Sheet2日报/成本利润表，并提供跨库（Excel × SQLite）综合分析能力。
compatibility:
    - Python
    - SQLite
---

# 数据库管理 Skill

本 skill 用于管理两个数据库：
- `D:\0_QuantLab\0107_FuturesOptionData\Quant_Data_Base.db` (期权+期货技术指标)
- `D:\0_QuantLab\1215_CashFlowTable\position_data.db` (机构持仓分析)

## Skill 安装说明

### 正确安装步骤

1. **创建 skill 目录**：将 SKILL.md 放到 `.claude/skills/` 下的单独目录
   ```
   C:/Users/andys/.claude/skills/<skill-name>/SKILL.md
   ```

2. **配置 settings.json**：在 `extraKnownMarketplaces` 和 `enabledPlugins` 中添加配置
   ```json
   "extraKnownMarketplaces": {
     "<skill-name>-local": {
       "source": {
         "source": "directory",
         "path": "C:/Users/andys/.claude/skills/<skill-name>"
       }
     }
   },
   "enabledPlugins": {
     "<skill-name>@<skill-name>-local": true
   }
   ```

### 常见问题

**问题1**：直接指向 plugin 目录不行
- 错误：`path: "C:/Users/andys/.claude/plugins/user-plugins/xxx"`
- 正确：`path: "C:/Users/andys/.claude/skills/xxx"`

**原因**：plugin 目录结构复杂，需要把 SKILL.md 提取到 skills 目录

**问题2**：目录嵌套层数不对
- 错误：`skills/xxx/xxx/SKILL.md`（嵌套两层）
- 正确：`skills/xxx/SKILL.md`（直接放在技能名下）

---

## 数据库文件位置

### 数据库1: Quant_Data_Base.db (期权+期货技术指标)
```
D:\0_QuantLab\0107_FuturesOptionData\Quant_Data_Base.db
```

### 数据库2: position_data.db (机构持仓分析)
```
D:\0_QuantLab\1215_CashFlowTable\position_data.db
```

## 数据库结构

### Quant_Data_Base.db

数据库采用三层架构设计：

| 层级 | 表名 | 说明 |
|------|------|------|
| **配置层** | `config_variety_option` | 期权品种配置 |
| **配置层** | `config_indicator_option` | 期权指标配置 |
| **配置层** | `config_variety_future` | 期货品种配置 |
| **配置层** | `config_indicator_future` | 期货指标配置 |
| **状态层** | `status_download_log` | 下载历史记录 |
| **状态层** | `status_data_coverage` | 数据覆盖情况 |
| **状态层** | `status_download_log_future` | 期货下载历史 |
| **状态层** | `status_data_coverage_future` | 期货数据覆盖 |
| **数据层** | `data_option` | 期权日频数据 |
| **数据层** | `data_future` | 期货技术指标数据 |
| **数据层** | `data_option_ticks` | 期权分钟级Tick数据 |

## 表结构详情

### data_option（期权日频数据）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| variety_code | TEXT | 品种代码（RB/I/SF/SM/JM） |
| contract_code | TEXT | 合约代码 |
| time | DATE | 交易日期 |
| indicator_code | TEXT | 指标代码 |
| indicator_name | TEXT | 指标名称 |
| value | REAL | 指标值 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

**唯一约束**: (variety_code, contract_code, time, indicator_code)

### data_future（期货技术指标数据）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| variety_code | TEXT | 品种代码 |
| contract_code | TEXT | 合约代码 |
| time | DATE | 交易日期 |
| indicator_code | TEXT | 指标代码 |
| indicator_name | TEXT | 指标名称 |
| value | REAL | 指标值 |

### data_option_ticks（期权分钟级数据）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| variety_code | TEXT | 品种代码 |
| contract_code | TEXT | 合约代码 |
| time | TIMESTAMP | 时间（精确到秒） |
| indicator_code | TEXT | 指标代码 |
| indicator_name | TEXT | 指标名称 |
| value | REAL | 指标值 |

## 期权指标列表（18个）

| 指标代码 | 指标名称 | 指标组 |
|---------|---------|--------|
| ths_underlying_short_name_option | 标的简称 | 标的 |
| ths_option_total_volume_option | 总成交量 | 成交量 |
| ths_option_total_oi_option | 总持仓量 | 持仓量 |
| ths_option_total_amount_option | 总成交额 | 成交额 |
| ths_option_call_volume_option | 认购成交量 | 成交量 |
| ths_option_put_volume_option | 认沽成交量 | 成交量 |
| ths_option_call_oi_option | 认购持仓量 | 持仓量 |
| ths_option_put_oi_option | 认沽持仓量 | 持仓量 |
| ths_option_call_amount_option | 认购成交额 | 成交额 |
| ths_option_put_amount_option | 认沽成交额 | 成交额 |
| ths_option_total_volume_pcr_option | 成交量PCR | PCR |
| ths_option_total_oi_pcr_option | 持仓量PCR | PCR |
| ths_option_total_amount_pcr_option | 成交额PCR | PCR |

## 期货指标列表（10个）

| 指标代码 | 指标名称 | 指标组 |
|---------|---------|--------|
| ths_open_price_future | 开盘价 | 价格 |
| ths_high_price_future | 最高价 | 价格 |
| ths_close_price_future | 收盘价 | 价格 |
| ths_close_no_forward_future | 收盘价(不含期权) | 价格 |
| ths_vol_future | 成交量 | 成交量 |
| ths_long_position_future | 多头持仓 | 持仓量 |
| ths_short_position_future | 空头持仓 | 持仓量 |
| ths_chg_ratio_future | 涨跌幅 | 涨跌 |
| ths_chg_future | 涨跌额 | 涨跌 |
| ths_open_interest_future | 持仓量 | 持仓量 |

## 当前数据覆盖情况

| 品种 | 起始日期 | 结束日期 | 交易天数 |
|------|---------|---------|---------|
| RB（螺纹钢） | 2025-09-01 | 2026-03-27 | 136天 |
| I（铁矿石） | 2025-09-01 | 2026-03-27 | 136天 |
| SF（硅铁） | 2025-09-01 | 2026-03-27 | 136天 |
| SM（锰硅） | 2025-09-01 | 2026-03-27 | 136天 |
| JM（焦煤） | 2025-09-01 | 2026-03-27 | 136天 |

## 数据记录统计

| 表名 | 记录数 |
|------|-------|
| data_option | 465,621 条 |
| data_future | 15,627 条 |
| data_option_ticks | 226,293 条 |

## 如何读取数据

### 使用 OptionDatabase 类

```python
from Core.shared.database import OptionDatabase

# 连接数据库
with OptionDatabase('Quant_Data_Base.db') as db:
    # 查询期权数据
    df = db.query_option_data(
        variety_code='RB',
        indicator_codes=['ths_option_total_volume_option'],
        start_date='2025-09-01',
        end_date='2025-12-31'
    )

    # 查看品种配置
    varieties = db.get_active_varieties()
    print(varieties)

    # 查看指标配置
    indicators = db.get_active_indicators()
    print(indicators)

    # 查看数据覆盖情况
    coverage = db.check_data_coverage('RB', '2025-09-01', '2025-12-31')
    print(coverage)
```

### 直接使用 SQLite

```python
import sqlite3
import pandas as pd

conn = sqlite3.connect('Quant_Data_Base.db')

# 查询期权数据
df = pd.read_sql_query('''
    SELECT * FROM data_option
    WHERE variety_code = 'RB'
    AND time BETWEEN '2025-09-01' AND '2025-12-31'
    ORDER BY time, contract_code
''', conn)

# 查询特定指标
df = pd.read_sql_query('''
    SELECT time, contract_code, value
    FROM data_option
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_option_total_volume_option'
    AND time = '2025-12-31'
''', conn)

conn.close()
```

## 如何写入数据

```python
from Core.shared.database import OptionDatabase

# 批量插入期权数据
records = [
    {
        'variety_code': 'RB',
        'contract_code': 'RB2605C3300.SHF',
        'time': '2025-12-31',
        'indicator_code': 'ths_option_total_volume_option',
        'indicator_name': '总成交量',
        'value': 10000
    }
]

with OptionDatabase('Quant_Data_Base.db') as db:
    db.insert_option_data(records)

# 或使用 DataFrame 批量插入
df = pd.DataFrame(records)
with OptionDatabase('Quant_Data_Base.db') as db:
    db.bulk_insert_option_data(df)
```

## 可衍生的分析指标

### 1. PCR 比率（Puts/Calls Ratio）

```sql
-- 计算成交量PCR
SELECT time,
    SUM(CASE WHEN indicator_code = 'ths_option_put_volume_option' THEN value ELSE 0 END) /
    SUM(CASE WHEN indicator_code = 'ths_option_call_volume_option' THEN value ELSE 0 END) as volume_pcr
FROM data_option
WHERE variety_code = 'RB'
GROUP BY time
ORDER BY time;
```

**解读**:
- PCR > 1: 市场偏空情绪
- PCR < 1: 市场偏多情绪
- PCR 极端值可能预示反转

### 2. 波动率指标

```sql
-- 获取隐含波动率数据
SELECT time, contract_code, value as iv
FROM data_option
WHERE variety_code = 'RB'
AND indicator_code = 'ths_implied_volatility_option'
ORDER BY time;
```

**可计算**:
- IV 曲面（不同行权价的IV）
- IV 高低价差（skew）
- IV 期限结构

### 3. 持仓量分析

```sql
-- 计算持仓量变化
SELECT time,
    SUM(CASE WHEN indicator_code = 'ths_option_call_oi_option' THEN value ELSE 0 END) as call_oi,
    SUM(CASE WHEN indicator_code = 'ths_option_put_oi_option' THEN value ELSE 0 END) as put_oi
FROM data_option
WHERE variety_code = 'RB'
GROUP BY time
ORDER BY time;
```

### 4. 价差分析（Spread）

```sql
-- 计算同一行权价的认购认沽价差
SELECT a.time, a.contract_code,
    a.value as call_price, b.value as put_price,
    a.value - b.value as spread
FROM data_option a
JOIN data_option b ON a.variety_code = b.variety_code
    AND a.time = b.time
    AND a.contract_code = REPLACE(b.contract_code, 'C', 'P')
    AND a.indicator_code = 'ths_option_close_price_option'
    AND b.indicator_code = 'ths_option_close_price_option'
WHERE a.variety_code = 'RB'
ORDER BY a.time;
```

### 5. 套利机会识别

```sql
-- 识别价格错配（理论上有套利机会）
SELECT time, contract_code, value as time_value
FROM data_option
WHERE variety_code = 'RB'
AND indicator_code = 'ths_time_value_option'
AND value < 0;  -- 负时间价值可能是套利机会
```

### 6. 成交量加权PCR

```sql
-- 按成交量加权计算PCR
SELECT time,
    SUM(CASE WHEN indicator_code = 'ths_option_put_volume_option' THEN value ELSE 0 END) * 1.0 /
    SUM(CASE WHEN indicator_code = 'ths_option_call_volume_option' THEN value ELSE 0 END) as weighted_pcr
FROM data_option
WHERE variety_code = 'RB'
GROUP BY time;
```

## 常用查询示例

### 查询某日所有合约的成交量

```python
import sqlite3
conn = sqlite3.connect('Quant_Data_Base.db')
cursor = conn.cursor()

cursor.execute('''
SELECT contract_code, value
FROM data_option
WHERE variety_code = 'RB'
AND indicator_code = 'ths_option_total_volume_option'
AND time = '2026-03-27'
ORDER BY value DESC
''')
for row in cursor.fetchall():
    print(f'{row[0]}: {row[1]}')

conn.close()
```

### 查询某品种的数据日期范围

```python
import sqlite3
conn = sqlite3.connect('Quant_Data_Base.db')
cursor = conn.cursor()

cursor.execute('''
SELECT MIN(time), MAX(time), COUNT(DISTINCT time)
FROM data_option
WHERE variety_code = 'RB'
''')
row = cursor.fetchone()
print(f'日期范围: {row[0]} ~ {row[1]} (共{row[2]}天)')

conn.close()
```

### 查询最新交易日数据

```python
import sqlite3
conn = sqlite3.connect('Quant_Data_Base.db')
cursor = conn.cursor()

# 获取最新日期
cursor.execute('''
SELECT MAX(time) FROM data_option WHERE variety_code = 'RB'
''')
latest_date = cursor.fetchone()[0]

# 获取该日数据
cursor.execute('''
SELECT contract_code, indicator_code, value
FROM data_option
WHERE variety_code = 'RB' AND time = ?
ORDER BY contract_code
''', (latest_date,))

print(f'最新日期: {latest_date}')
for row in cursor.fetchall()[:10]:
    print(f'  {row[0]} {row[1]}: {row[2]}')

conn.close()
```

### 查询各指标的数据完整性

```python
import sqlite3
conn = sqlite3.connect('Quant_Data_Base.db')
cursor = conn.cursor()

cursor.execute('''
SELECT indicator_code, COUNT(DISTINCT time) as days, COUNT(*) as records
FROM data_option
WHERE variety_code = 'RB'
GROUP BY indicator_code
ORDER BY indicator_code
''')

print('各指标数据情况:')
for row in cursor.fetchall():
    print(f'  {row[0]}: {row[1]}天, {row[2]}条记录')

conn.close()
```

---

## position_data.db 数据库结构

### 数据库概述

`position_data.db` 存储机构期货持仓数据，用于分析市场情绪。数据层级：**合约 → 品种 → 产业链**

### 表结构

| 表名 | 说明 | 粒度 |
|------|------|------|
| `contract_position` | 单合约持仓 | 合约+日期 |
| `variety_position` | 品种汇总持仓 | 品种+日期 |
| `industry_position` | 产业链平均 | 产业链+日期 |
| `variety_config` | 品种配置 | 品种 |
| `download_progress` | 下载进度追踪 | 品种+日期段 |

### contract_position（单合约持仓）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| thscode | TEXT | 合约代码（如 RB2601.SHF） |
| time | DATE | 交易日期 |
| long_position | REAL | 机构多头持仓量 |
| short_position | REAL | 机构空头持仓量 |
| net_position | REAL | 净持仓 = 多头 - 空头 |
| net_ratio | REAL | 净多头比例 |

**唯一约束**: (thscode, time)

### variety_position（品种持仓）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| variety_code | TEXT | 品种代码（如 RB） |
| time | DATE | 交易日期 |
| total_long | REAL | 12期合约多头总和 |
| total_short | REAL | 12期合约空头总和 |
| net_position | REAL | 净持仓 |
| net_ratio | REAL | 净多头比例 |
| contract_count | INTEGER | 参与合约数 |

**唯一约束**: (variety_code, time)

### industry_position（产业链持仓）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| industry_name | TEXT | 产业链代码（如 BlackChain） |
| time | DATE | 交易日期 |
| avg_net_ratio | REAL | 平均净多头比例 |
| variety_count | INTEGER | 参与品种数 |

**唯一约束**: (industry_name, time)

### variety_config（品种配置）

| 字段 | 类型 | 说明 |
|------|------|------|
| variety_code | TEXT | 品种代码 |
| variety_name | TEXT | 品种名称 |
| industry | TEXT | 所属产业链 |
| exchange | TEXT | 交易所 |
| contract_pattern | TEXT | 合约代码模式 |
| contract_months | INTEGER | 合约月份数 |

### 产业分类

| 产业代码 | 说明 | 代表品种 |
|---------|------|---------|
| BlackChain | 黑色产业链 | RB, HC, I, J, JM, ZC, SF, SM |
| IndustrialMetal | 工业金属 | CU, AL, NI, PB, SN, ZN |
| PreciousMetal | 贵金属 | AU, AG, PD, PT |
| EnergyChem | 能源化工 | SC, LU, BU, L, PP, MA, TA |
| SoftComm | 软商品 | RU, CF, SR, SP |
| Agriculture | 农产品 | A, M, Y, P, C |

## 如何读取 position_data.db

### 查询单合约持仓

```python
import sqlite3

conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

# 查询螺纹钢2025-12-17的合约持仓
cursor.execute('''
SELECT thscode, long_position, short_position, net_position, net_ratio
FROM contract_position
WHERE thscode LIKE 'RB%' AND time = '2025-12-17'
ORDER BY net_ratio DESC
''')

print('螺纹钢单合约持仓:')
for row in cursor.fetchall():
    print(f'  {row[0]}: 多头={row[1]:.0f}, 空头={row[2]:.0f}, 净比例={row[4]:.2%}')

conn.close()
```

### 查询品种净多头比例

```python
import sqlite3

conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

# 查询品种级别持仓
cursor.execute('''
SELECT variety_code, total_long, total_short, net_position, net_ratio, contract_count
FROM variety_position
WHERE time = '2025-12-17'
ORDER BY net_ratio DESC
''')

print('品种净多头比例:')
for row in cursor.fetchall():
    print(f'  {row[0]}: 净比例={row[4]:.2%}, 合约数={row[5]}')

conn.close()
```

### 查询产业链平均净多头比例

```python
import sqlite3

conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

# 查询产业链平均
cursor.execute('''
SELECT industry_name, avg_net_ratio, variety_count
FROM industry_position
WHERE time = '2025-12-17'
ORDER BY avg_net_ratio DESC
''')

print('产业链净多头比例:')
for row in cursor.fetchall():
    print(f'  {row[0]}: 平均净比例={row[1]:.2%}, 品种数={row[2]}')

conn.close()
```

## 可衍生的分析指标

### 1. 净多头比例（Net Long Ratio）

```python
# 计算公式
net_ratio = (long_position - short_position) / (long_position + short_position)
# 范围: -1 ~ 1
# >0 表示净多头, <0 表示净空头
```

**解读**:
- `net_ratio > 0.2`: 机构高度看多
- `net_ratio > 0`: 机构净多头
- `net_ratio = 0`: 多空平衡
- `net_ratio < 0`: 机构净空头
- `net_ratio < -0.2`: 机构高度看空

### 2. 持仓变化趋势

```python
# 计算日变化
SELECT time, net_ratio
FROM variety_position
WHERE variety_code = 'RB'
ORDER BY time
-- 观察净多头比例的时间序列变化
```

### 3. 产业轮动分析

```python
# 比较不同产业链的净多头比例
SELECT industry_name, avg_net_ratio
FROM industry_position
WHERE time = '2025-12-17'
ORDER BY avg_net_ratio DESC
-- 识别资金流向：哪些产业链获得更多机构青睐
```

### 4. 跨库关联分析

结合 `Quant_Data_Base.db` 的技术指标进行综合分析：

```python
# 同步查询两个数据库
# 1. 从 position_data.db 获取机构持仓净多头比例
# 2. 从 Quant_Data_Base.db 获取期货价格、成交量、MACD等
# 3. 分析机构持仓与技术指标的领先/滞后关系
```

## 常用查询示例

### 查询某品种最新净多头比例

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

# 获取最新日期
cursor.execute('SELECT MAX(time) FROM variety_position WHERE variety_code = "RB"')
latest_date = cursor.fetchone()[0]

# 获取最新数据
cursor.execute('''
SELECT net_ratio, total_long, total_short, contract_count
FROM variety_position
WHERE variety_code = 'RB' AND time = ?
''', (latest_date,))

row = cursor.fetchone()
print(f'螺纹钢 ({latest_date}):')
print(f'  净多头比例: {row[0]:.2%}')
print(f'  多头持仓: {row[1]:.0f}')
print(f'  空头持仓: {row[2]:.0f}')
print(f'  合约数: {row[3]}')

conn.close()
```

### 查询产业链时间序列

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

cursor.execute('''
SELECT time, avg_net_ratio
FROM industry_position
WHERE industry_name = 'BlackChain'
ORDER BY time DESC
LIMIT 30
''')

print('黑色产业链最近30个交易日:')
for row in cursor.fetchall():
    print(f'  {row[0]}: {row[1]:.2%}')

conn.close()
```

## 统一数据库访问

可以通过统一的访问入口操作两个数据库：

### 访问 Quant_Data_Base.db

```python
from Core.shared.database import OptionDatabase

with OptionDatabase('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db') as db:
    # 查询期权数据
    df = db.query_option_data(
        variety_code='RB',
        indicator_codes=['ths_option_total_volume_option'],
        start_date='2025-09-01',
        end_date='2025-12-31'
    )
```

### 访问 position_data.db

```python
import sqlite3

# 直接使用 SQLite 连接
conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

# 查询品种持仓
cursor.execute('''
SELECT variety_code, net_ratio
FROM variety_position
WHERE time = '2025-12-17'
ORDER BY net_ratio DESC
''')

for row in cursor.fetchall():
    print(f'{row[0]}: {row[1]:.2%}')

conn.close()
```

## 跨库综合分析示例

结合两个数据库进行综合分析：

```python
import sqlite3

# 连接两个数据库
pos_conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
opt_conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')

pos_cursor = pos_conn.cursor()
opt_cursor = opt_conn.cursor()

# 1. 获取螺纹钢机构净多头比例
pos_cursor.execute('''
    SELECT net_ratio FROM variety_position
    WHERE variety_code = 'RB' AND time = '2025-12-17'
''')
net_ratio = pos_cursor.fetchone()[0]

# 2. 获取螺纹钢期货成交量
opt_cursor.execute('''
    SELECT value FROM data_future
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_vol_future'
    AND time = '2025-12-17'
''')
volume = opt_cursor.fetchone()[0]

print(f'螺纹钢: 机构净多头比例={net_ratio:.2%}, 成交量={volume:.0f}')

pos_conn.close()
opt_conn.close()
```

---

# Excel 数据读取扩展

本部分补充对投研体系中 Excel 数据源的结构化解读和读取方法，覆盖 **现货价格**、**成本利润**、**进出口** 三大模块。

## Excel 文件总览

| 文件名 | 更新时点 | 数据源 | Sheet数 | 核心内容 |
|--------|---------|--------|---------|---------|
| `【每日更新】0830 现货价格价差.xlsx` | 08:30 | Mysteel/SMM | 2 | 现货价格、进出口价、价差 |
| `【每日更新】0930 成本利润跟踪_钢联_指标列表.md` | 09:30 | Mysteel/钢联 | — | 成本利润跟踪指标清单 |
| `【每日更新】0800 钢材价格成本利润出口SMM 口径.xlsx` | 08:00 | SMM | 13 | 钢材价格、成本、利润、汇率 |

### Excel 文件路径

```
D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\01-知识库\数据指标\分表指标\
├── 【每日更新】0830 现货价格价差.xlsx
├── 【每日更新】0930 成本利润跟踪_钢联_指标列表.md
└── 【每日更新】0800 钢材价格成本利润出口SMM 口径.xlsx
```

---

## 一、【每日更新】0830 现货价格价差.xlsx

数据来源：Mysteel（我的钢铁网）/ SMM  
规模：Sheet1 5901行 × 182列；Sheet2 37行 × 20列

### Sheet 1：现货价格价差一览（主数据长表）

#### 行结构（每组指标占 8 行元数据 + N 行时序）

```
Row 1  : 品种标签行（品种名称 / 指标组标题）
Row 2  : 字段标签行（指标名称 / 排名序号 2-N）
Row 3  : 指标名称行（完整中文名称）
Row 4  : 单位 / 频率 / 时间区间（起始日期列）
Row 5  : 数据来源 / 指标编码（起始日期列）
Row 6  : 频度 / ID编码（起始日期列）
Row 7  : 时间区间 / 结束时间（起始日期列）
Row 8  : 指标描述 / 说明（起始日期列）
Row 9+ : 时间序列数据行（日期 + 各指标值）
```

#### 列分组结构

```
Col 0-17   : 左侧元数据保留区
Col 18     : 建龙团队标签 / 日期标注
Col 22-24  : 铁矿石价格指数（62%/65%Fe CFR北方）
Col 31-68  : 国内综合钢材价格指数（螺纹/热卷/冷轧/中板/镀锌等）
Col 70-96  : 国内分城市成交/汇总价格（按品名+产地+城市）
Col 98-100 : 城市价格补充（螺纹/热卷/镀锌/特钢）
Col 103-144: 进出口价格（FOB/CFR，东南亚/印度/日本/蒙古/中国）
Col 146-154: 原料成交价格（重废/焦炭/硅锰/硅铁/电极）
Col 158-181: 其他（月度数据/手动更新标注/空列）
```

#### 核心指标编码对照

| 指标名称 | Mysteel 编码 | 单位 | 数据区间 |
|---------|------------|------|---------|
| PB粉：61.5%Fe：日照港：力拓 | ID01009985 | 元/吨 | 2012-12-28 ~ |
| Mysteel焦炭价格指数 | ID00022388 | 元/吨 | 2013-05-15 ~ |
| 炼焦煤：价格指数：中国 | ID00034610 | 元/吨 | 2015-01-05 ~ |
| 低硫主焦煤：价格指数：中国 | ID00048871 | 元/吨 | 2004-11-02 ~ |
| Mysteel废钢价格指数 | ID00002034 | 元/吨 | 2004-03-29 ~ |
| Mysteel铁合金价格指数：硅锰 | ID00003118 | 元/吨 | 2003-04-23 ~ |
| Mysteel铁合金价格指数：硅铁 | ID00003147 | 元/吨 | 2003-04-23 ~ |
| 方坯：Q235：汇总价格：唐山 | ID00002455 | 元/吨 | 2003-10-20 ~ |

### Sheet 2：现货价格价差日报（汇总）

#### 布局（双栏并列）

```
Col 0     : 空列（行号对齐）
Col 1     : 钢材大类（建材/卷板/特钢/管型材）
Col 2     : 钢材品种（具体规格+城市）
Col 3-8   : 最新价/日涨跌/周涨跌/月涨跌/月涨跌幅/年同比/年涨跌幅
Col 9     : 空列（左右分隔）
Col 10    : 原料大类（铁矿石/炼焦煤/喷吹煤/动力煤/焦炭/合金/电极/废钢/钢坯）
Col 11    : 原料品种
Col 12-17 : 同上价格指标（最新价/日涨跌/周涨跌/月涨跌/月涨跌幅/）
```

#### 钢材品种列表（Sheet2）

| 大类 | 品种 |
|------|------|
| 建材 | 螺纹钢：沈阳/北京/上海/广州/西安/成都；出口：中国FOB；进口：东南亚CFR |
| 卷板 | 热卷：沈阳/天津/上海/乐从/西安/成都；冷轧：上海；中厚板：上海；镀锌：上海；热轧带钢：无锡；无取向硅钢：上海；取向硅钢：武汉 |
| 特钢 | 碳结圆钢：杭州；合结钢40Cr：杭州；齿轮钢20CrMnTi：无锡；工业普圆：邯郸；冷镦钢：海盐 |
| 管型材 | H型钢：上海；焊管：天津；流体管：聊城 |

#### 原料品种列表（Sheet2）

| 大类 | 品种 |
|------|------|
| 铁矿石 | 普指61%；PB粉日照港；铁精粉唐山 |
| 炼焦煤 | 炼焦煤指数；低硫/中硫/高硫主焦煤；蒙煤甘其毛都 |
| 喷吹煤 | 无烟喷吹煤长治潞安；俄罗斯CFR |
| 动力煤 | 秦皇岛港；印尼FOB；澳大利亚FOB |
| 焦炭 | 准一级焦日钢到厂；日照港湿熄；冶金焦出口FOB |
| 合金 | 硅锰内蒙古；硅铁宁夏；锰矿加蓬/南非半碳酸 |
| 电极 | 超高功率/高功率Φ500江苏 |
| 废钢 | 重废上海；日本出口；日本→中国CFR |
| 钢坯 | 唐山钢坯；方坯东南亚/印度CFR |

---

## 二、【每日更新】0930 成本利润跟踪（钢联）

数据来源：Mysteel / 钢联数据  
指标总数：219+ 个，分 9 个指标组

### 指标分组

| 分组 | 指标数 | 代表指标 |
|------|--------|---------|
| 原燃料 | 30 | 铁矿落地利润/焦化利润/焦煤进口利润 |
| 全国 | 20 | Mysteel普钢价格指数/钢坯成本/铁水成本/高炉利润率 |
| 螺纹钢 | 29 | 分城市螺纹成交价/高炉利润（分城市） |
| 冷轧 | 12 | 冷卷-热卷区域价差/冷轧加工费（分城市） |
| 合金 | 11 | 硅铁/硅锰生产利润（分省：甘肃/宁夏/青海/陕西/内蒙古/广西/贵州） |
| 盘面利润 | 24 | 螺纹01/05/10合约盘面利润；热卷01/05/10；焦炭01/05/09 |
| 进出口利润 | 18 | 热卷/螺纹出口利润（东南亚/迪拜）；钢坯进口利润（越南/印度/独联体） |
| 钢材进出口 | 39 | 粗钢/钢材产量/进出口量/库存/表观消费量 |
| 价格 | 36 | 全品种Mysteel绝对价格指数 |

### 关键成本利润指标编码

| 指标名称 | 编码 | 单位 |
|---------|------|------|
| 螺纹钢：高炉：利润：中国 | ID_5343A0EF | 元/吨 |
| 螺纹钢：高炉：利润：全国 | ID_E4F58036 | 元/吨 |
| 热轧板卷：毛利：中国 | ID_5000E790 | 元/吨 |
| 冷轧板卷：毛利：中国 | ID_004E4C2F | 元/吨 |
| 01合约螺纹钢盘面利润 | ID_B53DAEA3 | 元/吨 |
| 05合约螺纹钢盘面利润 | ID_436EC953 | 元/吨 |
| 10合约螺纹钢盘面利润 | ID_B90991D2 | 元/吨 |
| 螺纹钢：高炉利润率 | ID_48C270A0 | % |
| 螺纹钢：电炉利润率 | ID_6373D742 | % |
| 螺纹钢：出口利润：东南亚 | ID_4D6BC3CB | 元/吨 |
| 钢坯：进口利润：越南产 | ID_FDD768E6 | 元/吨 |

---

## 三、【每日更新】0800 SMM钢材价格成本利润出口

数据来源：SMM 行情数据库  
规模：13 个 Sheet，主表 47行 × 45列，长表 3410行 × 26列

### Sheet 清单

| Sheet编号 | 名称 | 行数 | 核心内容 |
|---------|------|------|---------|
| 0 | 综合 | 47 | 钢材价格、成本、利润主体指标汇总表 |
| 1 | 汇率-人民币 | 3320 | 人民币汇率历史 |
| 2 | 成本 | 3410 | 分品种成本分解（长表） |
| 3 | 利润 | 3410 | 分品种利润衍生（长表） |
| 4 | 螺纹钢 | 5227 | 螺纹钢分品级价格明细 |
| 5 | 线材 | 5203 | 线材分品级价格明细 |
| 6 | 冷轧 | 5203 | 冷轧分品级价格明细 |
| 7 | 方坯 | 3410 | 方坯分品级价格明细 |
| 8 | 角钢 | 5900 | 角钢分品级价格明细 |
| 9 | 槽 | 5203 | 槽钢分品级价格明细 |
| 10 | 汇率-SMM | 1263 | SMM国际汇率列表 |
| 11 | 参数 | 106 | 参数配置表 |
| 12 | 字段 | 26 | 字段字典/说明 |

### 指标命名规范

```
{指标类型}_{品种}_{市场}_{币种}

分解:
├─ 指标类型: PRICE(价格), COST(成本), MARGIN(利润), EXPORT(出口)
├─ 品种: RB(螺纹), CZL(冷轧), XC(线材), FB(方坯) 等
├─ 市场: DM(国内), FOB(出口), CFR(进口) 等
└─ 币种: CNY(人民币), USD(美元) 等
```

### 关键 SMM 指标

| 指标编码 | 指标名称 | 单位 | 说明 |
|---------|--------|------|------|
| PRICE_RB_DM | 螺纹钢HRB400E线圈20mm库存报价 | 元/吨 | 国内现货库存价 |
| EXPORT_RB_20_FOB | 螺纹钢B500B冷轧20-50mm福海FOB价 | USD/吨 | 出口FOB |
| SMM_RB_FOB | SMM螺纹钢出口FOB价格(16-20mm B500B均值) | USD/吨 | 国际出口参考 |
| EXPORT_CZL_SPCC_FOB | 冷轧板SPCC 1mm福周FOB价 | USD/吨 | 冷轧出口FOB |
| EXPORT_CZL_SPCC_CFR | 冷轧板SPCC 1mm印度CFR价 | USD/吨 | 冷轧进口CFR |

### 衍生计算逻辑

```python
# 1. 出口毛利（人民币化）
export_margin_cny = (export_price_usd * exchange_rate) - production_cost - export_fee

# 2. 利润率
profit_margin_rate = export_margin_cny / (export_price_usd * exchange_rate)

# 3. 汇率敏感度（∂毛利/∂汇率）
fx_sensitivity = export_price_usd  # 近似：成本相对汇率固定

# 4. 套利空间
arbitrage_space = export_margin_cny - domestic_margin_cny
```

---

## 四、Excel 读取代码模板

### 读取 0830 Sheet2 日报（推荐方式）

```python
import openpyxl
import pandas as pd
from datetime import datetime

def read_spot_daily_report(file_path):
    """
    读取【每日更新】0830 现货价格价差.xlsx 的日报Sheet
    双栏结构：Col 1-8=钢材 | Col 10-17=原料
    """
    wb = openpyxl.load_workbook(file_path, data_only=True)
    ws = wb['现货价格价差（日报）']

    steel_rows = []
    material_rows = []

    for row in ws.iter_rows(min_row=2, values_only=True):
        # 钢材部分（Col 1-8）
        if row[1] and row[1] not in ['大类', None]:
            steel_rows.append({
                '大类': row[1],
                '品种': row[2],
                '最新价': row[3],
                '日涨跌': row[4],
                '周涨跌': row[5],
                '月涨跌': row[6],
                '月涨跌幅': row[7],
                '年同比': row[8],
            })

        # 原料部分（Col 10-17）
        if row[10] and row[10] not in ['大类', None]:
            material_rows.append({
                '大类': row[10],
                '品种': row[11],
                '最新价': row[12],
                '日涨跌': row[13],
                '周涨跌': row[14],
                '月涨跌': row[15],
                '月涨跌幅': row[16],
                '年同比': row[17],
            })

    return pd.DataFrame(steel_rows), pd.DataFrame(material_rows)


# 使用示例
steel_df, mat_df = read_spot_daily_report(
    r'D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge'
    r'\01-知识库\数据指标\分表指标\【每日更新】0830 现货价格价差.xlsx'
)

print("=== 钢材现货 ===")
print(steel_df.to_string())

print("\n=== 原料现货 ===")
print(mat_df.to_string())
```

### 读取 0830 Sheet1 长表（指定指标列）

```python
import openpyxl
import pandas as pd
from datetime import datetime

def read_spot_long_table(file_path, sheet_name, indicator_col_index, skip_meta_rows=8):
    """
    读取 0830 Sheet1 长表格式
    参数:
        file_path: Excel文件路径
        sheet_name: Sheet名称
        indicator_col_index: 指标所在列索引（0-based）
        skip_meta_rows: 元数据行数（默认8行）
    返回:
        DataFrame(time, value)
    """
    wb = openpyxl.load_workbook(file_path, data_only=True)
    ws = wb[sheet_name]

    dates = []
    values = []

    for row in ws.iter_rows(min_row=skip_meta_rows + 1, values_only=True):
        date_cell = row[18]  # 日期列固定在 Col 18
        value_cell = row[indicator_col_index]

        if date_cell and isinstance(date_cell, datetime):
            dates.append(date_cell.strftime('%Y-%m-%d'))
            values.append(value_cell)

    return pd.DataFrame({'time': dates, 'value': values})


# 示例：读取 PB粉 日照港 价格（假设在 Col 24）
df_pb = read_spot_long_table(
    file_path='【每日更新】0830 现货价格价差.xlsx',
    sheet_name='现货价格价差一览',
    indicator_col_index=24
)
print(df_pb.tail())
```

### 读取 SMM 综合表

```python
import openpyxl
import pandas as pd

def read_smm_summary(file_path):
    """
    读取【每日更新】0800 SMM 综合表
    Row 0-2: 空白
    Row 3:   指标大类 (价格/成本/利润/汇率)
    Row 4:   指标细分 (单位/来源/市场)
    Row 5+:  各品种数据行
    Col 0:   指标名称
    Col 1-2: 最新N日数据
    Col 3-10: 周/月/年环比
    """
    wb = openpyxl.load_workbook(file_path, data_only=True)
    ws = wb['综合']

    records = []
    for row in ws.iter_rows(min_row=5, values_only=True):
        if row[0] and isinstance(row[0], str):
            records.append({
                '指标名称': row[0],
                '最新价': row[1],
                '日涨跌': row[2],
                '周涨跌': row[3],
                '月涨跌': row[4],
                '月涨跌幅': row[5],
                '年同比': row[6],
                '年涨跌幅': row[7],
            })

    return pd.DataFrame(records)


# 使用示例
df_smm = read_smm_summary(
    r'D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge'
    r'\01-知识库\数据指标\分表指标\【每日更新】0800 钢材价格成本利润出口SMM 口径.xlsx'
)
print(df_smm[df_smm['指标名称'].str.contains('螺纹钢')].to_string())
```

### 读取 SMM 长表（成本/利润）

```python
def read_smm_long_table(file_path, sheet_name):
    """
    读取 SMM 成本/利润 Sheet（长表格式）
    Row 0-5: 表头
    Row 6+:  数据行
    Col 0:   日期
    Col 1+:  各指标列
    """
    wb = openpyxl.load_workbook(file_path, data_only=True)
    ws = wb[sheet_name]

    # 读取表头（指标名称）
    headers = [cell.value for cell in ws[6]]

    records = []
    for row in ws.iter_rows(min_row=7, values_only=True):
        if row[0] and isinstance(row[0], str):
            record = dict(zip(headers, row))
            records.append(record)

    return pd.DataFrame(records)


# 使用示例
df_cost = read_smm_long_table(
    file_path='【每日更新】0800 钢材价格成本利润出口SMM 口径.xlsx',
    sheet_name='成本'
)
df_profit = read_smm_long_table(
    file_path='【每日更新】0800 钢材价格成本利润出口SMM 口径.xlsx',
    sheet_name='利润'
)
print(df_cost.tail())
```

---

## 五、跨库综合分析

### Excel 现货价 × 数据库技术指标

```python
import sqlite3
import openpyxl
import pandas as pd
from datetime import datetime

# ========== Step 1: 从 Excel 读取螺纹钢现货价 ==========
def get_rb_spot_price(excel_path):
    wb = openpyxl.load_workbook(excel_path, data_only=True)
    ws = wb['现货价格价差（日报）']

    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[2] and '螺纹钢' in str(row[2]) and '上海' in str(row[2]):
            return {
                'date': datetime.now().date(),  # 可用文件修改时间
                'spot_price': row[3],
                'chg_daily': row[4],
                'chg_monthly': row[6],
            }
    return None


# ========== Step 2: 从数据库读取螺纹钢期货收盘价 ==========
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')

# 最新收盘价
df_fut = pd.read_sql_query('''
    SELECT time, value as fut_close
    FROM data_future
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_close_price_future'
    ORDER BY time DESC
    LIMIT 1
''', conn)

conn.close()

# ========== Step 3: 期现价差分析 ==========
spot = get_rb_spot_price(
    r'D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge'
    r'\01-知识库\数据指标\分表指标\【每日更新】0830 现货价格价差.xlsx'
)

if spot and not df_fut.empty:
    basis = df_fut.iloc[0]['fut_close'] - spot['spot_price']
    print(f"日期: {df_fut.iloc[0]['time']}")
    print(f"期货收盘: {df_fut.iloc[0]['fut_close']:.0f} 元/吨")
    print(f"现货报价: {spot['spot_price']:.0f} 元/吨")
    print(f"期现基差: {basis:.0f} 元/吨")
```

### Excel 成本利润 × 数据库持仓分析

```python
import sqlite3
import openpyxl

# Step 1: 从 Excel 读取螺纹钢盘面利润
wb = openpyxl.load_workbook(
    r'D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge'
    r'\01-知识库\数据指标\分表指标\【每日更新】0830 现货价格价差.xlsx',
    data_only=True
)
ws = wb['现货价格价差一览']

# 盘面利润指标在 Col ~170-180 区域（需按实际列索引调整）
profit_data = []
for row in ws.iter_rows(min_row=9, values_only=True):
    if row[18] and '螺纹钢' in str(row[0]):
        profit_data.append({'time': row[18], 'profit': row[170]})

# Step 2: 从 position_data.db 读取机构净多头比例
conn = sqlite3.connect('D:/0_QuantLab/1215_CashFlowTable/position_data.db')
cursor = conn.cursor()

cursor.execute('''
    SELECT time, net_ratio
    FROM variety_position
    WHERE variety_code = 'RB'
    ORDER BY time DESC
    LIMIT 30
''')

pos_data = [{'time': r[0], 'net_ratio': r[1]} for r in cursor.fetchall()]
conn.close()

# Step 3: 利润与净多头比例对比
print("螺纹钢盘面利润 vs 机构净多头比例:")
for p, pos in zip(profit_data[:10], pos_data[:10]):
    print(f"  {p['time']} | 盘面利润: {p['profit']:.0f} | 净多头比例: {pos['net_ratio']:.2%}")
```

---

## 六、Excel 数据与数据库的字段映射

| Excel 数据源 | 对应数据库 | 映射逻辑 |
|-------------|-----------|---------|
| 0830 螺纹钢分城市现货价 | Quant_Data_Base.db / data_future | 现货价与期货价对比 → 期现基差 |
| 0830 焦炭/铁矿现货价 | Quant_Data_Base.db / data_future | 原料现货 × 盘面利润 → 成本验证 |
| 0930 盘面利润（螺纹/热卷） | Quant_Data_Base.db / data_future | 盘面利润 × 期货价格交叉验证 |
| 0930 进出口利润 | Quant_Data_Base.db / data_future | 出口利润 × 汇率 × 期货 → 套利机会 |
| 0930 钢材进出口量 | Quant_Data_Base.db / data_option | 进出口量 × PCR → 供需情绪 |
| SMM 成本长表 | Quant_Data_Base.db / data_future | 成本 × 盘面利润 → 利润中枢估计 |
| position_data.db 净多头比例 | 任意 Excel 价格指标 | 机构行为 × 价格走势 → 趋势研判 |
