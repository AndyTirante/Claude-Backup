# iFind 指标代码完整列表

## 一、期货技术指标

### 1.1 基础价格指标（4个）

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_open_price_future` | 开盘价 | 空 | 日开盘价 |
| `ths_high_price_future` | 最高价 | 空 | 日最高价 |
| `ths_low_future` | 最低价 | 空 | 日最低价 |
| `ths_close_price_future` | 收盘价 | 空 | 日收盘价 |

### 1.2 趋势指标（部分）

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_ma_future` | MA移动平均线 | 周期数，如`20` | N日简单移动平均 |
| `ths_macd_future` | MACD指标 | `12,26,9` | MACD(12,26,9) |
| `ths_ema_future` | EMA指数移动平均 | 周期数 | 指数移动平均 |
| `ths_boll_future` | 布林带 | `20,2` | 中轨±2倍标准差 |
| `ths_dpo_future` | DPO区间震荡线 | 周期数 | 去趋势价格振荡器 |
| `ths_mtm_future` | MTM动量指标 | 周期数 | 动量指标 |
| `ths_trix_future` | TRIX三重指数平均 | 周期数 | 三重指数平均 |
| `ths_variance_future` |  Variance方差 | 周期数 | 价格方差 |

### 1.3 震荡指标（部分）

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_kdj_future` | KDJ随机指标 | `9,3,3` | 随机指标 |
| `ths_rsi_future` | RSI相对强弱指标 | 周期数，如`14` | RSI |
| `ths_wr_future` | WR威廉指标 | 周期数，如`14` | 威廉指标 |
| `ths_cci_future` | CCI顺势指标 | 周期数 | 商品通道指数 |
| `ths_bias_future` | BIAS乖离率 | 周期数 | 乖离率 |
| `ths_psy_future` | PSY心理线 | 周期数 | 心理线 |

### 1.4 成交量指标（部分）

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_vol_future` | 成交量 | 空 | 日成交量 |
| `ths_obv_future` | OBV能量潮 | 空 | 能量潮 |
| `ths_mfi_future` | MFI资金流量指标 | 周期数 | 资金流量指标 |
| `ths_vr_future` | VR成交量比率 | 周期数 | 成交量比率 |

### 1.5 持仓量指标

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_long_position_future` | 多头持仓 | `日期,排名数` | 前N名多头合计 |
| `ths_short_position_future` | 空头持仓 | `日期,排名数` | 前N名空头合计 |
| `ths_open_interest_future` | 持仓量 | 空 | 持仓量 |

### 1.6 涨跌指标

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_chg_ratio_future` | 涨跌幅 | 空 | 日涨跌幅(%) |
| `ths_chg_future` | 涨跌额 | 空 | 日涨跌额 |

---

## 二、期权指标

### 2.1 成交量指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_option_total_volume_option` | 总成交量 | 空 |
| `ths_option_call_volume_option` | 认购成交量 | 空 |
| `ths_option_put_volume_option` | 认沽成交量 | 空 |
| `ths_option_call_amount_option` | 认购成交额 | 空 |
| `ths_option_put_amount_option` | 认沽成交额 | 空 |

### 2.2 持仓量指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_option_total_oi_option` | 总持仓量 | 空 |
| `ths_option_call_oi_option` | 认购持仓量 | 空 |
| `ths_option_put_oi_option` | 认沽持仓量 | 空 |

### 2.3 PCR指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_option_total_volume_pcr_option` | 成交量PCR | 空 |
| `ths_option_total_oi_pcr_option` | 持仓量PCR | 空 |
| `ths_option_total_amount_pcr_option` | 成交额PCR | 空 |

### 2.4 波动率指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_implied_volatility_option` | 隐含波动率 | 空 |

### 2.5 价格指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_close_price_option` | 期权收盘价 | 空 |
| `ths_underlying_close_option` | 标的收盘价 | 空 |

### 2.6 价值指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_time_value_option` | 时间价值 | 空 |
| `ths_inner_value_option` | 内在价值 | 空 |
| `ths_option_theoretical_price_option` | 理论价格 | 空 |

### 2.7 标的指标

| 指标代码 | 指标名称 | jsonparam |
|---------|---------|-----------|
| `ths_underlying_short_name_option` | 标的简称 | 空 |

### 2.8 保证金指标

| 指标代码 | 指标名称 | jsonparam | 说明 |
|---------|---------|-----------|------|
| `ths_trade_deposit_option` | 交易保证金 | 空 | 期权合约交易保证金 |

**保证金说明**：
- 交易保证金 = max(期权权利金, 保证金参数) × 合约乘数
- 用于覆盖次日价格波动风险
- 各交易所保证金比例不同

---

## 三、jsonparam 参数格式详解

### 3.1 持仓量指标参数

**格式**：`日期,排名数`

```python
# 获取前20名机构持仓
THS_DS(
    'RBZL.SHF',
    'ths_long_position_future;ths_short_position_future',
    '2025-12-17,20;2025-12-17,20',  # 日期,排名数
    '',
    '2025-11-17',
    '2025-12-17'
)
```

**排名数说明**：
- `1` = 第1名机构
- `20` = 前20名机构合计（常用）
- `23` = 前23名机构合计

### 3.2 技术指标参数

**格式**：逗号分隔的参数列表

```python
# MACD指标 (12日EMA, 26日EMA, 信号线9日EMA)
THS_DS('RB2601.SHF', 'ths_macd_future', '12,26,9', '', '2025-09-01', '2025-12-31')

# KDJ指标 (N,M1,M2)
THS_DS('RB2601.SHF', 'ths_kdj_future', '9,3,3', '', '2025-09-01', '2025-12-31')

# 布林带 (周期, 倍数)
THS_DS('RB2601.SHF', 'ths_boll_future', '20,2', '', '2025-09-01', '2025-12-31')

# RSI (周期)
THS_DS('RB2601.SHF', 'ths_rsi_future', '14', '', '2025-09-01', '2025-12-31')
```

### 3.3 期权指标参数

期权指标通常不需要参数，jsonparam 留空：

```python
# 多个期权指标，参数用空字符串对应
THS_DS(
    'RB2605C3300.SHF',
    'ths_option_total_volume_option;ths_option_total_oi_option',
    ';',  # 两个空参数
    '',
    '2025-09-01',
    '2025-12-31'
)
```

---

## 四、指标组分类速查

### 4.1 按数据类型

| 数据类型 | 指标数量 | 代表指标 |
|---------|---------|---------|
| 价格 | ~10 | OHLC, 收盘价, 权利金 |
| 成交量 | ~8 | 成交量, 成交额, OBV, MFI |
| 持仓量 | ~6 | 多头持仓, 空头持仓, OI |
| 技术指标 | ~40 | MACD, KDJ, RSI, BOLL |
| PCR | 3 | 成交量PCR, 持仓量PCR, 成交额PCR |
| 保证金 | 1 | 交易保证金 |

### 4.2 按应用场景

| 场景 | 指标代码 |
|------|---------|
| 日频技术分析 | `ths_macd_future`, `ths_kdj_future`, `ths_rsi_future` |
| 持仓结构分析 | `ths_long_position_future`, `ths_short_position_future` |
| 期权情绪分析 | `ths_option_total_volume_pcr_option` |
| 波动率分析 | `ths_implied_volatility_option` |
| 套利分析 | `ths_time_value_option`, `ths_inner_value_option` |
| 保证金风控 | `ths_trade_deposit_option` |
