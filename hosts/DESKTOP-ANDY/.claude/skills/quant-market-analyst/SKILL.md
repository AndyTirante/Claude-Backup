---
name: quant-market-analyst
description: 量化市场分析 - 黑色系期货期权每日分析、PCR环比变化、持仓结构、Skew解读、套利机会等要点
---

# 量化市场分析师

## 概述

本skill用于黑色系（螺纹RB、热卷HC、铁矿I、焦煤JM、焦炭J、硅铁SF、锰硅SM）的日常市场分析，涵盖期货、期权、情绪指标的多维度分析。

---

## 重点关注指标

### 1. PCR三维分析

| 指标 | 阈值 | 说明 |
|------|------|------|
| 成交PCR | 低区<阈值 | 认购更活跃=偏多 |
| 持仓PCR | 高区>阈值 | 认沽更活跃=偏空 |
| 成交额PCR | 对比确认 | 资金强度 |

**品种阈值**: RB(85%/15%)、I(80%/20%)、SF/SM(75%/25%)

### 2. 持仓结构变化率（OI变化）

| 指标 | 计算方式 | 信号 |
|------|----------|------|
| 1日变化 | OI_PCR.diff(1) | 短期突变，阈值abs>0.1 |
| 5日变化 | OI_PCR.diff(5) | 中期趋势，阈值abs>0.15 |

- **负值**: 认购持仓增加，中期偏多
- **正值**: 认沽持仓增加，中期偏空

### 3. Skew（波动率偏斜）

**公式**: Skew = ATM认购IV - ATM认沽IV

| 数值 | 解读 |
|------|------|
| 负值大 | 市场更愿意买上涨弹性，不担心下跌风险 |
| 正值大 | 市场更担心下跌风险 |
| **极值组合**: Skew极负 + PCR极低 + IV高位 = 多头情绪过热，防回调 |

### 4. IV百分位

| 分位 | 信号 |
|------|------|
| >80% | 卖方机会，期权贵 |
| <20% | 买方机会，期权便宜 |
| 历史高位+Skew负 | 多头情绪过热 |

### 5. 量价仓分析

| 状态 | 信号 |
|------|------|
| 涨+放量+增仓 | 多头强化 |
| 跌+放量+增仓 | 空头强化 |
| 涨+缩量+减仓 | 上涨钝化 |
| 跌+缩量+减仓 | 下跌钝化 |

### 6. 超买/超卖（分位）

- 分位>90%：严重超买，不宜追高
- 分位<10%：严重超卖，不宜追空

---

## 分析维度

### 第一层：方向判断

- 价格相对MA20：偏强/偏弱/中性
- 量价仓：多头强化/空头强化/上涨钝化/下跌钝化
- PCR：偏多/偏空/背离
- IV/HV：波动率扩张/收敛

### 第二层：结构判断

- 跨期价差：近月强or远月强
- 跨品种价差：哪个品种更强
- 产业链利润：利润分配

### 第三层：风险识别

- IV Percentile：期权贵不贵
- IV Premium：预期vs现实
- Skew：市场怕跌还是想涨
- 持仓结构变化率：资金流向

### 多因子交叉

| 组合 | 信号 |
|------|------|
| PCR低+价格强 | 多头共振 |
| PCR高+价格弱 | 空头共振 |
| PCR低+价格弱 | 背离，反弹关注 |
| PCR高+价格强 | 背离，回调关注 |
| 情绪极端+放量增仓 | 真强化 |
| 情绪极端+缩量减仓 | 假动作/钝化 |

---

## 核心信号识别

### 短期与中期背离（SM案例）

| 指标 | 数值 | 信号 |
|------|------|------|
| 成交PCR | 0.29 | 短期极度看多 |
| Skew | -8.30% | 短期市场强烈看涨 |
| 5日OI变化 | +0.08 | 中期认沽增仓，资金撤退 |
| IV分位 | 94% | 期权贵 |

**结论**: 短期情绪极度看涨，但中期资金在减仓 → 多头情绪过热，防回调

### 极端套利机会

- 跨品种分位5%：HC-SM、RB-SM、JM-SF、SF-SM等
- **核心策略**: 做多SM空SF（硅铁/锰硅比值回归）

---

## 策略建议框架

1. **顺势交易**: 价格强+放量增仓+PCR顺势
2. **背离预警**: 价格涨但缩量减仓，情绪过热
3. **极值反转**: PCR极端+情绪极端+IV极值
4. **结构交易**: 跨期极端+跨品种极端+协整偏离

---

## 数据查询

### 数据库路径
`D:\0_QuantLab\0107_FuturesOptionData\Quant_Data_Base.db`

### 期权数据查询

```python
import sqlite3
import pandas as pd

conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')

# 查询持仓结构变化率
varieties = ['RB', 'I', 'SF', 'SM']
for v in varieties:
    sql = f'''
    SELECT time,
           SUM(CASE WHEN indicator_code = 'ths_option_call_oi_option' THEN value ELSE 0 END) as call_oi,
           SUM(CASE WHEN indicator_code = 'ths_option_put_oi_option' THEN value ELSE 0 END) as put_oi
    FROM data_option
    WHERE variety_code = '{v}'
    GROUP BY time
    ORDER BY time DESC
    LIMIT 10
    '''
    df = pd.read_sql(sql, conn)
    df['oi_pcr'] = df['put_oi'] / df['call_oi'].replace(0, float('nan'))
    df['chg_1d'] = df['oi_pcr'].diff(1)
    df['chg_5d'] = df['oi_pcr'].diff(5)
    print(f'{v}: OI_PCR={df["oi_pcr"].iloc[-1]:.2f}, 5日变化={df["chg_5d"].iloc[-1]:.2f}')

conn.close()
```

### 运行分析程序

```bash
cd D:/0_QuantLab/0107_FuturesOptionData
python ".App/.Analyze/Analysis_周频策略分析报告/weekly_analysis.py"
```

---

## 输出格式

### 综述模板

- 方向：偏强/偏弱/震荡
- 最强品种：
- 最弱品种：
- 优先策略：

### 分品种模板

- 价格与支撑阻力
- 量价仓信号
- PCR与持仓结构
- IV与Skew
- 综合判断（是否有背离）

### 策略建议

- 顺势交易
- 套利策略
- 期权策略
- 风险提示

---

## 文件保存规则

### 保存路径
```
D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\02-市场跟踪\市场数据解读\
```

### 文件命名
```
黑色系市场日频数据解读_YYYYMMDD.md
```
例如：`黑色系市场日频数据解读_20260415.md`

### 保存时机
- 每次运行 `/quant-market-analyst` 分析后，将完整报告保存到上述路径
- 优先使用"黑色系市场日频数据解读"命名模板

---

## 三层判断框架（核心方法论）

### 第一层：先判断方向

优先看：
- 价格相对 MA20：偏强 / 偏弱 / 中性
- 量价仓：增仓上涨、增仓下跌、减仓上涨、减仓下跌
- PCR：偏多 / 偏空 / 背离
- IV / HV：波动率扩张还是收敛

目的：判断市场更像趋势延续、高位震荡、下跌衰减还是等待突破

### 第二层：再判断结构

重点看：
- 跨期价差
- 跨品种价差
- 产业链利润
- 协整偏离

目的：判断哪个品种更强/更弱，是现实强还是预期强，适合单边还是套利

### 第三层：最后判断风险

重点看：
- IV Percentile / Rank
- IV Premium
- Skew
- 综合情绪指数
- 持仓结构变化率

目的：判断适不适合追，适不适合买权/卖权，市场是不是已经交易过头

---

## 各指标快速解读

### 1. 跨期价差

- 价差走扩：近月更强，通常是现实更紧、交割更紧、现货更强
- 价差走弱：远月更强，通常是现实一般、预期更强
- 极端高位：继续扩大的赔率下降，但未必立刻反转
- 极端低位：继续压缩空间有限，但未必立刻回归
- **风险提示**：交割月、逼仓、仓单受限时，跨期会非常极端，不能机械做均值回归

### 2. 跨品种价差

- 原料强、成材弱：成本推动，利润被压缩
- 成材强、原料弱：需求修复，利润改善
- 热卷强于螺纹：制造业、出口、板材需求偏强
- 螺纹强于热卷：建材、地产、基建逻辑偏强
- 矿螺比上升：矿强螺弱，钢厂利润受压
- 煤焦价差变化：焦化利润在重分配
- 硅铁/锰硅比变化：合金内部供需预期变化

### 3. 产业链利润

- 利润高：供给扩张意愿增强，后续容易有产量压力
- 利润低/亏损：供给收缩预期增强
- 原料涨、成材不涨：中游承压
- 成材涨、原料不涨：利润修复
- **注意**：亏损不一定马上减产，尤其在套保充分、现金流刚性、政策保供时

### 4. 量价仓（最常用）

| 状态 | 信号 |
|------|------|
| 涨+放量+增仓 | 多头强化 |
| 跌+放量+增仓 | 空头强化 |
| 涨+缩量+减仓 | 上涨钝化 |
| 跌+缩量+减仓 | 下跌钝化 |

**进阶读法**：
- 增仓上涨：新多主导
- 减仓上涨：空头回补主导
- 增仓下跌：新空主导
- 减仓下跌：多头止损主导

**注意**：
- 高位增仓上涨，既可能是突破，也可能是最后冲顶
- 低位放量下跌，既可能是破位，也可能是恐慌出清

### 5. HV（历史波动率）

- HV高：最近真实波动大
- HV低：市场平静，可能蓄势
- HV20/HV40 > 1.2：短期波动扩张，趋势加速
- HV20/HV40 < 0.8：短期波动压缩，趋势衰减或等待突破

### 6. IV Premium = IV - HV

- Premium 高：期权对未来波动定价明显高于现实，卖方时间价值优势大
- Premium 低或负：未来波动定价偏保守，买方赔率改善

### 7. IV期限结构

- Contango（远月高于近月）：市场担心未来风险
- Backwardation（近月高于远月）：风险集中在眼前

### 8. 综合情绪指数

- 极度偏空：容易超跌反弹
- 极度偏多：容易高位回落
- 中性区间：趋势延续概率更高

### 9. 协整检验

- 协整显著：长期有回归关系，可做相对价值
- 偏离极端：适合统计套利，不等于立刻反转

### 10. 持仓结构变化率（OI变化）

- 1日突变：事件驱动可能增强
- 5日持续上升：防御情绪持续积累
- 5日持续下降：进攻情绪持续积累
- 连续3日同向：趋势确认度更高

---

## 四种使用套路

### 1. 顺势确认（趋势跟随）

特征：
- 价格强
- 放量增仓
- PCR顺势
- IV/HV抬升

### 2. 背离预警（防追高、防杀跌）

特征：
- 价格涨，但缩量减仓
- 情绪过热，但价格创新高失败
- 期权偏多，但Skew/IV不配合

### 3. 极值反转（左侧埋伏）

特征：
- PCR极端
- 情绪极端
- IV极高或极低
- 跨期/跨品种分位极端

### 4. 结构交易（套利）

特征：
- 跨期极端
- 跨品种极端
- 协整偏离
- 期限结构/偏斜失衡

---

## 多因子共振读法

### 1. PCR × 价格
- PCR低 + 价格强：多头强化
- PCR高 + 价格弱：空头强化
- PCR低 + 价格弱：背离，关注反弹
- PCR高 + 价格强：背离，关注回调

### 2. PCR × 量价仓
- 情绪极端 + 放量增仓：趋势真强化
- 情绪极端 + 缩量减仓：趋势钝化

### 3. IV × 价格
- IV上升 + 价格上涨：趋势加速/事件驱动
- IV上升 + 价格下跌：恐慌释放
- IV低位 + 横盘：蓄势突破
- IV下行 + 价格下跌：下跌衰减

### 4. 产业链联动
- 铁矿涨 + 螺纹涨：产业链正向共振
- 铁矿涨 + 螺纹不涨：利润被压缩
- 焦煤涨 + 焦炭不涨：焦化利润承压
- 原料强、成材弱：成本驱动
- 成材强、原料一般：需求驱动

### 5. 情绪 × IV
- 极度偏空 + IV高位：恐慌极致，容易反弹
- 极度偏多 + IV低位：亢奋极致，容易回落

---

## 最容易犯的错

1. **把极值当成立刻反转** - 极值只能说明赔率变了，不代表马上拐头
2. **只看一个指标** - 单个指标噪音很大，至少两三个一起看
3. **把情绪指标当方向指标** - PCR、情绪指数很多时候是辅助
4. **忽略品种特性** - 铁矿、焦煤、硅锰、螺纹的行为模式不一样

---

## 期权数据读取规则

### 数据库路径
```
D:\0_QuantLab\0107_FuturesOptionData\Quant_Data_Base.db
```

### data_option 表结构

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| variety_code | TEXT | 品种代码（RB/I/SF/SM/JM） |
| contract_code | TEXT | 合约代码 |
| time | DATE | 交易日期（YYYY-MM-DD） |
| indicator_code | TEXT | 指标代码 |
| indicator_name | TEXT | 指标名称 |
| value | REAL | 指标值 |

**唯一约束**: (variety_code, contract_code, time, indicator_code)

### 期权指标一览（18个）

| 指标代码 | 指标名称 |
|---------|---------|
| ths_underlying_short_name_option | 标的简称 |
| ths_option_total_volume_option | 总成交量 |
| ths_option_total_oi_option | 总持仓量 |
| ths_option_total_amount_option | 总成交额 |
| ths_option_call_volume_option | 认购成交量 |
| ths_option_put_volume_option | 认沽成交量 |
| ths_option_call_oi_option | 认购持仓量 |
| ths_option_put_oi_option | 认沽持仓量 |
| ths_option_call_amount_option | 认购成交额 |
| ths_option_put_amount_option | 认沽成交额 |
| ths_option_total_volume_pcr_option | 成交量PCR |
| ths_option_total_oi_pcr_option | 持仓量PCR |
| ths_option_total_amount_pcr_option | 成交额PCR |
| ths_implied_volatility_option | 隐含波动率 |
| ths_close_price_option | 期权收盘价 |
| ths_underlying_close_option | 标的收盘价 |
| ths_time_value_option | 时间价值 |
| ths_inner_value_option | 内在价值 |

### 合约代码格式（三个交易所不同）

| 交易所 | 品种 | 格式 | 示例 |
|--------|------|------|------|
| 上期所(SHF) | RB | `{品种}{YYMM}{C/P}{行权价}.SHF` | `RB2604C3050.SHF` |
| 大商所(DCE) | I, JM | `{品种}{YYMM}-C/P-{行权价}.DCE` | `I2604-C-800.DCE` |
| 郑商所(CZC) | SF, SM | `{品种}{YMM}{C/P}{行权价}.CZC` | `SF604C5600.CZC` |

**注意**: 郑商所使用 YMM 格式（如604表示2026年4月），其他交易所使用 YYMM 格式

### 行权价提取方法

```python
# 上期所格式: RB2604C3050.SHF -> 3050
if 'C' in code or 'P' in code:
    strike = code.split('C')[1].split('P')[0] if 'C' in code else code.split('P')[1]
    strike = strike.replace('.SHF', '')

# 大商所格式: I2604-C-800.DCE -> 800
if '-C-' in code or '-P-' in code:
    strike = code.split('-C-')[1].split('-P-')[0] if '-C-' in code else code.split('-P-')[1]
    strike = strike.replace('.DCE', '')
```

### 认购/认沽期权识别

```python
# 上期所
is_call = 'C' in contract_code  # 如 RB2604C3050.SHF
is_put = 'P' in contract_code    # 如 RB2604P3050.SHF

# 大商所/郑商所
is_call = '-C-' in contract_code  # 如 I2604-C-800.DCE
is_put = '-P-' in contract_code   # 如 I2604-P-800.DCE
```

### 数据读取示例

#### 查询某日期各品种PCR

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')
cursor = conn.cursor()

for variety in ['RB', 'I', 'SF', 'SM', 'JM']:
    cursor.execute('''
        SELECT value FROM data_option
        WHERE variety_code = ?
        AND indicator_code = 'ths_option_total_volume_pcr_option'
        AND time = '2026-04-08'
        LIMIT 1
    ''', (variety,))
    result = cursor.fetchone()
    pcr = f"{result[0]:.2f}" if result else "N/A"
    print(f'{variety}: PCR = {pcr}')

conn.close()
```

#### 查询持仓结构（计算OI_PCR）

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')

sql = '''
SELECT time,
       SUM(CASE WHEN indicator_code = 'ths_option_call_oi_option' THEN value ELSE 0 END) as call_oi,
       SUM(CASE WHEN indicator_code = 'ths_option_put_oi_option' THEN value ELSE 0 END) as put_oi
FROM data_option
WHERE variety_code = 'RB'
GROUP BY time
ORDER BY time DESC
LIMIT 10
'''

cursor = conn.cursor()
cursor.execute(sql)
for row in cursor.fetchall():
    oi_pcr = row[2] / row[1] if row[1] > 0 else 0
    print(f'{row[0]}: 认购OI={row[1]:.0f}, 认沽OI={row[2]:.0f}, OI_PCR={oi_pcr:.2f}')

conn.close()
```

#### 获取ATM附近期权数据

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')
cursor = conn.cursor()

# 1. 获取标的收盘价
cursor.execute('''
    SELECT value FROM data_option
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_underlying_close_option'
    AND time = '2026-04-08'
    LIMIT 1
''')
underlying_price = cursor.fetchone()[0]
print(f'标的收盘价: {underlying_price}')

# 2. 获取ATM附近期权价格（认购）
cursor.execute('''
    SELECT contract_code, value
    FROM data_option
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_close_price_option'
    AND time = '2026-04-08'
    AND contract_code LIKE 'RB2604C%'
    ORDER BY contract_code
    LIMIT 10
''')
print('\n认购期权价格:')
for row in cursor.fetchall():
    print(f'  {row[0]}: {row[1]}')

conn.close()
```

#### 波动率曲面分析

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')
cursor = conn.cursor()

# 获取某日期某品种所有合约的隐波
cursor.execute('''
    SELECT contract_code, value as iv
    FROM data_option
    WHERE variety_code = 'RB'
    AND indicator_code = 'ths_implied_volatility_option'
    AND time = '2026-04-08'
    ORDER BY contract_code
''')

iv_data = {}
for row in cursor.fetchall():
    code = row[0]
    # 提取行权价
    if 'C' in code:
        strike = int(code.split('C')[1].replace('.SHF', ''))
    else:
        strike = int(code.split('P')[1].replace('.SHF', ''))
    iv_data[strike] = row[1]

# 计算 Skew = ATM认购IV - ATM认沽IV
# 需要分别查询C和P
# ... (根据实际需求实现)

conn.close()
```

### 当前数据覆盖

| 品种 | 起始日期 | 结束日期 | 合约数 | 记录数 |
|------|---------|---------|--------|--------|
| RB（螺纹钢） | 2025-09-01 | 2026-04-09 | 192 | 88,148 |
| I（铁矿石） | 2025-09-01 | 2026-04-09 | 295 | 141,171 |
| SF（硅铁） | 2025-09-01 | 2026-04-09 | 205 | 97,529 |
| SM（锰硅） | 2025-09-01 | 2026-04-09 | 191 | 96,975 |
| JM（焦煤） | 2025-09-01 | 2026-04-09 | 200 | 122,278 |

### 常用查询技巧

1. **按时间范围查询**
```python
WHERE time BETWEEN '2026-04-01' AND '2026-04-08'
```

2. **按合约代码模糊匹配**
```python
WHERE contract_code LIKE 'RB2604C%'    -- 所有RB2604认购
WHERE contract_code LIKE '%C%'         -- 所有认购期权
WHERE contract_code LIKE '%P%'         -- 所有认沽期权
```

3. **按指标批量查询**
```python
WHERE indicator_code IN ('ths_option_total_volume_option', 'ths_option_total_oi_option')
```

4. **获取最新日期**
```python
SELECT MAX(time) FROM data_option WHERE variety_code = 'RB'
```

5. **数据透视（宽表格式）**
```python
-- 将长表转为宽表，每行一个合约
SELECT contract_code, time,
       MAX(CASE WHEN indicator_code = 'ths_close_price_option' THEN value END) as price,
       MAX(CASE WHEN indicator_code = 'ths_implied_volatility_option' THEN value END) as iv
FROM data_option
WHERE variety_code = 'RB' AND time = '2026-04-08'
GROUP BY contract_code, time
```
