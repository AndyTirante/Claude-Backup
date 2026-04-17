---
name: ifind-api
description: 同花顺 iFind API 数据接口 - 期货期权数据采集利器。支持登录登出、日期序列(THS_DS)、历史行情(THS_HQ)、高频序列(THS_HF)、实时行情(THS_RQ)、日内快照(THS_SS)等函数。用于从iFind下载期权权利金、期货技术指标、持仓量、成交量等数据，并保存到SQLite数据库。
compatibility:
    - Python
    - iFinDPy
    - SQLite
---

# 同花顺 iFind API 数据接口

## 概述

本 skill 用于调用同花顺 iFind API 下载期货、期权数据。支持：
- 登录/登出管理
- 历史序列数据下载（日、周、月、年周期）
- 分钟级高频数据下载
- 实时行情查询
- 数据保存到 SQLite 数据库

**账号信息**：
- 主账号：`jlzg006` / `Qwe95147`
- 备用账号：`jlkgcs001`

---

## 一、安装与配置

### 1.1 安装 iFinDPy 模块

```bash
pip install iFinDPy
```

### 1.2 配置账号密码

在项目目录下创建或编辑 `config/ifind_credentials.json`：

```json
{
    "username": "jlzg006",
    "password": "Qwe95147",
    "api_timeout": 90,
    "request_delay": 0.5
}
```

### 1.3 导入模块

```python
from iFinDPy import THS_iFinDLogin, THS_iFinDLogout, THS_DS, THS_HQ, THS_HF, THS_RQ, THS_SS
```

---

## 二、登录与登出

### 2.1 THS_iFinDLogin 登录

```python
THS_iFinDLogin(username, password)
```

**参数**：

| 参数 | 类型 | 说明 |
|------|------|------|
| username | 字符串 | 数据接口账号ID |
| password | 字符串 | 账号对应的密码 |

**返回码**：

| 返回值 | 含义 |
|--------|------|
| `0` | 登录成功 |
| `-201` | 重复登录（已在线） |
| `-2` | 用户名或密码错误 |

**示例**：

```python
from iFinDPy import THS_iFinDLogin

result = THS_iFinDLogin('jlzg006', 'Qwe95147')
if result == 0:
    print("登录成功")
elif result == -201:
    print("已在线，无需重复登录")
else:
    print(f"登录失败，错误码: {result}")
```

> ⚠️ 注意：
> - 超时时间90秒
> - 不同电脑同时登录同一账号会产生互斥

### 2.2 THS_iFinDLogout 登出

```python
THS_iFinDLogout()
```

**返回码**：`0` 表示登出成功

```python
from iFinDPy import THS_iFinDLogout

result = THS_iFinDLogout()
if result == 0:
    print("登出成功")
```

---

## 三、THS_DS 日期序列（最常用）

获取选定证券品种的历史序列数据（日间行情、技术指标等）

### 3.1 函数签名

```python
THS_DS(thscode, jsonIndicator, jsonparam, globalparam, begintime, endtime)
```

### 3.2 参数详解

| 参数 | 说明 | 示例 |
|------|------|------|
| **thscode** | 合约代码（逗号分隔） | `'RBZL.SHF,RB2601.SHF'` |
| **jsonIndicator** | 指标名称（分号分隔多指标） | `'ths_long_position_future;ths_short_position_future'` |
| **jsonparam** | 格式：`日期,排名数`（分号分隔多指标） | `'2025-12-17,20;2025-12-17,20'` |
| **globalparam** | 全局参数设置 | `'Fill:Blank'` |
| **begintime** | 开始日期 YYYY-MM-DD | `'2025-11-17'` |
| **endtime** | 结束日期 YYYY-MM-DD | `'2025-12-17'` |

### 3.3 globalparam 全局参数

| 参数 | 选项 | 说明 |
|------|------|------|
| Interval | D/W/M/Q/S/Y | 日/周/月/季/半年/年 |
| Days | Tradedays/Alldays | 交易日/日历日 |
| Fill | Previous/Blank/数值 | 非交易间隔处理方式 |

**Fill 选项说明**：
- `Previous`：沿用之前数据
- `Blank`：空值
- `具体数值`：自定义数值填充

### 3.4 调用示例

```python
# 单指标单合约
result = THS_DS(
    'RBZL.SHF',
    'ths_long_position_future',
    '2025-12-17,1',
    '',
    '2025-11-17',
    '2025-12-17'
)

# 多指标多合约
result = THS_DS(
    'RBZL.SHF,HCZL.SHF',
    'ths_long_position_future;ths_short_position_future',
    '2025-12-17,20;2025-12-17,20',
    '',
    '2025-11-17',
    '2025-12-17'
)
```

### 3.5 关键注意事项

1. **日期格式**：所有日期参数统一使用 `YYYY-MM-DD`
2. **jsonparam日期**：建议与 endtime 保持一致，否则可能返回null
3. **多指标参数对齐**：指标数量必须与参数数量一一对应，用分号分隔
4. **排名数选择**：`1`=前1名机构，`20`=前20名，`23`=前23名

---

## 四、THS_HQ 历史行情

获取各证券品种的历史行情数据（日、周、月、年周期可选）

### 4.1 函数签名

```python
THS_HQ(thscode, jsonIndicator, jsonparam, begintime, endtime)
```

### 4.2 jsonparam 历史行情参数

| 参数 | 选项 | 说明 | 缺省值 |
|------|------|------|--------|
| Interval | D/W/M/Q/Y | 时间周期 | D |
| SampleInterval | D/W/M/Q/S/Y | 抽样周期 | D |
| Fill | Previous/Blank/Omit/数值 | 非交易间隔处理 | Previous |
| CPS | 1-7 | 复权方式 | 1 |
| baseDate | 日期 | 复权基点 | 1900-01-01 |
| PriceType | 1/2/3 | 债券报价类型(全价/净价/收益率) | 1 |
| Currency | MHB/GBH/RMB/YSHB | 货币类型 | YSHB |

**CPS 复权方式**：
- 1：不复权
- 2：前复权（分红再投）
- 3：后复权（分红再投）
- 4：全流通前复权
- 5：全流通后复权
- 6：前复权（现金分红）
- 7：后复权（现金分红）

### 4.3 调用示例

```python
THS_HQ(
    '300033.SZ',
    'open,high,low,close',
    'Currency:MHB,fill:Omit',
    '2024-01-13',
    '2025-01-13'
)
```

---

## 五、THS_HF 高频序列（分钟级）

获取证券的分钟历史K线行情、技术指标数据

### 5.1 函数签名

```python
THS_HF(thscode, jsonIndicator, jsonparam, begintime, endtime)
```

### 5.2 参数详解

| 参数 | 说明 | 示例 |
|------|------|------|
| thscode | 合约代码（逗号分隔） | `'600004.SH,300330.SZ'` |
| jsonIndicator | 指标名称（分号分隔） | `'close'` |
| jsonparam | 高频序列设置 | 见下方参数表 |
| begintime | 开始时间 | `'2025-01-01 09:15:00'` |
| endtime | 截止时间 | `'2025-01-13 15:15:00'` |

### 5.3 jsonparam 高频序列参数

| 参数 | 选项 | 说明 | 缺省值 |
|------|------|------|--------|
| startTime | HH:MM:SS | 每日数据开始时间 | - |
| endTime | HH:MM:SS | 每日数据截止时间 | - |
| timeformat | 空/LocalTime | 时间戳格式(北京/本地) | 空=北京 |
| Interval | 1/3/5/10/15/30/60 | 分钟周期 | 1 |
| Fill | Original/Previous/Blank/数值 | 非交易间隔处理 | Previous |
| CPS | no/forward/backward等 | 复权方式 | no |

### 5.4 调用示例

```python
THS_HF(
    '300033.SZ',
    'close',
    'CPS:forward1,Fill:Previous,timeformat:LocalTime,startTime:09:30:00,endTime:09:40:00',
    '2025-01-01 09:15:00',
    '2025-01-13 15:15:00'
)
```

---

## 六、THS_RQ 实时行情

获取对应证券品种的最新最近一笔行情数据

### 6.1 函数签名

```python
THS_RQ(thscode, jsonIndicator, jsonparam)
```

### 6.2 调用示例

```python
THS_RQ('300033.SZ,600030.SH', 'open;high;low;latest')
```

---

## 七、THS_SS 日内快照

获取对应证券品种的日内和历史的快照和盘口数据

### 7.1 函数签名

```python
THS_SS(thscode, jsonIndicator, jsonparam, begintime, endtime)
```

### 7.2 调用示例

```python
THS_SS(
    '300033.SZ',
    'latest',
    'dataType:Original',
    '2025-01-13 09:15:00',
    '2025-01-17 15:15:00'
)
```

---

## 八、返回结果结构

所有函数返回对象包含以下属性：

| 属性 | 说明 |
|------|------|
| errorcode | 错误码（0=成功，非0=失败） |
| errmsg | 错误信息 |
| indicators | 指标信息列表 |
| datatype | 指标格式 |
| perf | 请求耗时（毫秒） |
| dataVol | 数据量 |
| time | 时间列表 |
| thscode | 标的信息 |
| data | 数据内容（DataFrame/JSON/List/Table/Array） |

### 8.1 返回值处理示例

```python
result = THS_DS(...)

# 检查错误码
if result.errorcode != 0:
    print(f"错误: {result.errmsg} (错误码: {result.errorcode})")
else:
    # 获取数据
    df = result.data
    time_list = result.time
    thscode_list = result.thscode
    print(df)
```

---

## 九、错误码详解

### 9.1 登录相关

| 错误码 | 含义 | 处理方式 |
|--------|------|---------|
| `0` | 登录成功 | 正常 |
| `-201` | 重复登录 | 已在线，可继续使用 |
| `-2` | 用户名或密码错误 | 检查账号密码配置 |
| 其他 | 登录异常 | 检查网络或联系客服 |

### 9.2 数据请求相关

当 `result.errorcode != 0` 时，可通过 `result.errmsg` 获取具体错误信息。

**常见错误信息**：
- 合约代码不存在
- 日期格式错误
- 指标代码无效
- 超出流量限额

---

## 十、常用指标列表

### 10.1 持仓数据指标（期货）

| 指标代码 | 说明 | jsonparam格式 |
|---------|------|--------------|
| `ths_long_position_future` | 多头持仓 | `日期,排名数` |
| `ths_short_position_future` | 空头持仓 | `日期,排名数` |

### 10.2 期货技术指标

**基础价格（4个）**：

| 指标代码 | 说明 | jsonparam |
|---------|------|----------|
| `ths_open_price_future` | 开盘价 | 空 |
| `ths_high_price_future` | 最高价 | 空 |
| `ths_low_future` | 最低价 | 空 |
| `ths_close_price_future` | 收盘价 | 空 |

**趋势指标（部分）**：

| 指标代码 | 说明 | jsonparam |
|---------|------|----------|
| `ths_ma_future` | MA移动平均线 | 周期数 |
| `ths_macd_future` | MACD指标 | 12,26,9 |
| `ths_boll_future` | 布林带 | 20,2 |

**震荡指标（部分）**：

| 指标代码 | 说明 | jsonparam |
|---------|------|----------|
| `ths_kdj_future` | KDJ随机指标 | 9,3,3 |
| `ths_rsi_future` | RSI相对强弱指标 | 周期数 |
| `ths_wr_future` | WR威廉指标 | 周期数 |
| `ths_cci_future` | CCI顺势指标 | 周期数 |

**成交量指标（部分）**：

| 指标代码 | 说明 | jsonparam |
|---------|------|----------|
| `ths_obv_future` | OBV能量潮 | 空 |
| `ths_mfi_future` | MFI资金流量指标 | 周期数 |

### 10.3 期权指标

| 指标代码 | 指标名称 | 指标组 |
|---------|---------|--------|
| `ths_option_total_volume_option` | 总成交量 | 成交量 |
| `ths_option_total_oi_option` | 总持仓量 | 持仓量 |
| `ths_option_total_amount_option` | 总成交额 | 成交额 |
| `ths_option_call_volume_option` | 认购成交量 | 成交量 |
| `ths_option_put_volume_option` | 认沽成交量 | 成交量 |
| `ths_option_call_oi_option` | 认购持仓量 | 持仓量 |
| `ths_option_put_oi_option` | 认沽持仓量 | 持仓量 |
| `ths_option_total_volume_pcr_option` | 成交量PCR | PCR |
| `ths_option_total_oi_pcr_option` | 持仓量PCR | PCR |
| `ths_option_total_amount_pcr_option` | 成交额PCR | PCR |
| `ths_implied_volatility_option` | 隐含波动率 | 波动率 |
| `ths_close_price_option` | 期权收盘价/权利金 | 价格 |
| `ths_underlying_close_option` | 标的收盘价 | 标的 |
| `ths_time_value_option` | 时间价值 | 价值 |
| `ths_inner_value_option` | 内在价值 | 价值 |
| `ths_underlying_short_name_option` | 标的简称 | 标的 |
| `ths_trade_deposit_option` | 交易保证金 | 保证金 |

> 期权指标通常 jsonparam 留空 `''`

### 10.4 保证金指标（示例）

交易保证金是期权交易中的重要风控指标，用于计算持仓保证金。

**调用示例**：

```python
# 查询铁矿石期权交易保证金
THS_DS(
    'I2605-C-540.DCE',
    'ths_trade_deposit_option',
    '',
    '',
    '2026-03-14',
    '2026-04-14'
)
```

> 期权保证金通常按合约收取，与权利金无关，用于覆盖次日价格波动风险。

---

## 十一、合约代码格式

### 11.1 交易所后缀

| 交易所 | 后缀 |
|--------|------|
| 上海期货 | `.SHF` |
| 大连商品 | `.DCE` |
| 郑州商品 | `.CZC` |

### 11.2 主力合约命名

| 格式 | 示例 | 说明 |
|------|------|------|
| `XXZL.SHF` | `RBZL.SHF` | 螺纹钢主力连续 |
| `XX00.SHF` | `HC00.SHF` | 热卷主力（00格式） |
| `I00.DCE` | `I00.DCE` | 铁矿石主力 |

### 11.3 具体合约

| 格式 | 示例 | 说明 |
|------|------|------|
| `RB2601.SHF` | `RB2601.SHF` | 螺纹钢2026年1月 |
| `HC2601.SHF` | `HC2601.SHF` | 热卷2601合约 |
| `J2601.DCE` | `J2601.DCE` | 焦炭2601合约 |
| `J00.DCE` | `J00.DCE` | 焦炭主力 |
| `JM00.DCE` | `JM00.DCE` | 焦煤主力 |

### 11.4 期权合约格式

```
上期所(SHF): {品种}{YYMM}C{行权价}.SHF
  例: RB2605C3300.SHF

大商所(DCE): {品种}{YYMM}-C-{行权价}.DCE
  例: I2605-C-540.DCE

郑商所(CZC): {品种}{YMM}C{行权价}.CZC
  例: SF603C5100.CZC
```

---

## 十二、项目集成

### 12.1 项目中的核心模块

```
D:\0_QuantLab\0107_FuturesOptionData\
├── Core/
│   ├── option/
│   │   ├── option_collector.py      # 期权数据采集器
│   │   └── tick_collector.py         # 分钟级Tick采集
│   ├── future/
│   │   └── future_collector.py       # 期货数据采集器
│   └── shared/
│       ├── database.py               # 数据库操作
│       └── token_manager.py          # Token管理
├── config/
│   └── ifind_credentials.json        # 账号配置
└── Quant_Data_Base.db                # SQLite数据库
```

### 12.2 使用 OptionDatabase 类

```python
import sys
sys.path.insert(0, 'D:/0_QuantLab/0107_FuturesOptionData')

from Core.shared.database import OptionDatabase
from Core.option.option_collector import iFindOptionCollector
from Core.shared.token_manager import TokenManager
from Core.option.config_manager import ConfigManager

# 初始化组件
db = OptionDatabase('Quant_Data_Base.db')
token_mgr = TokenManager('config/ifind_credentials.json')
config_mgr = ConfigManager()

# 创建采集器
collector = iFindOptionCollector(db, token_mgr, config_mgr)

# 登录
if collector.login():
    # 下载数据
    collector.download_variety_batch(
        variety_code='RB',
        contract_codes=['RB2605C3300.SHF', 'RB2605C3350.SHF'],
        start_date='2025-09-01',
        end_date='2025-12-31',
        check_existing=True
    )
    # 登出
    collector.logout()
```

### 12.3 增量下载机制

项目支持智能增量下载，自动识别缺失数据：

```python
# check_existing=True 时启用增量下载
collector.download_variety_batch(
    variety_code='RB',
    contract_codes=['RB2605C3300.SHF'],
    start_date='2025-09-01',
    end_date='2025-12-31',
    check_existing=True  # 自动跳过已有数据
)
```

---

## 十三、常见问题

### Q1: 返回数据全是null？

**排查步骤**：
1. 检查 jsonparam 日期是否与 endtime 一致
2. 确认合约代码格式正确（含交易所后缀）
3. 验证日期范围内是否有交易日
4. 确认排名数设置正确（如 `20` 而非 `"20"`）

### Q2: 如何查询多个品种？

```python
# thscode 用逗号分隔
'RBZL.SHF,HCZL.SHF'
```

### Q3: 如何同时获取多头和空头？

```python
# jsonIndicator 用分号分隔
'ths_long_position_future;ths_short_position_future'
# jsonparam 也用分号对应
'2025-12-17,20;2025-12-17,20'
```

### Q4: 登录失败怎么办？

1. 检查账号密码是否正确
2. 检查网络连接
3. 确认账号是否在其他设备登录（互斥）

### Q5: 限流/流量用尽？

- 切换备用账号：`jlkgcs001`
- 降低请求频率（增加 `request_delay`）

---

## 附录：函数速查表

| 函数 | 用途 | 时间参数 |
|------|------|---------|
| THS_iFinDLogin | 登录 | 无 |
| THS_iFinDLogout | 登出 | 无 |
| THS_BD | 基础数据 | 无日期参数 |
| **THS_DS** | **日期序列** | begintime, endtime |
| THS_HQ | 历史行情 | begintime, endtime |
| THS_HF | 高频序列(分钟) | begintime(含时间), endtime(含时间) |
| THS_RQ | 实时行情 | 无 |
| THS_SS | 日内快照 | begintime(含时间), endtime(含时间) |
