# iFind API 快速参考卡片

## 常用命令速查

### 登录/登出

```python
from iFinDPy import THS_iFinDLogin, THS_iFinDLogout

# 登录
THS_iFinDLogin('jlzg006', 'Qwe95147')

# 登出
THS_iFinDLogout()
```

### THS_DS 日期序列

```python
THS_DS(
    'RBZL.SHF,RB2601.SHF',              # 合约代码
    'ths_long_position_future',           # 指标
    '2025-12-17,20',                     # 参数
    'Fill:Blank',                         # 全局参数
    '2025-09-01',                        # 开始日期
    '2025-12-31'                         # 结束日期
)
```

### 多指标查询

```python
THS_DS(
    'RBZL.SHF',
    'ths_long_position_future;ths_short_position_future',  # 多指标用分号
    '2025-12-17,20;2025-12-17,20',       # 对应参数也用分号
    '',
    '2025-09-01',
    '2025-12-31'
)
```

---

## 参数分隔符速记

| 分隔符 | 用于 | 示例 |
|--------|------|------|
| `,` | 多个合约 | `'RB2601.SHF,HC2601.SHF'` |
| `;` | 多个指标 | `'ths_close_price;ths_volume'` |
| `;` | 多个参数 | `'2025-12-17,20;2025-12-17,20'` |

---

## 常见合约代码

| 品种 | 主力连续 | 具体合约 |
|------|---------|---------|
| 螺纹钢 | `RBZL.SHF` | `RB2601.SHF` |
| 热卷 | `HCZL.SHF` | `HC2601.SHF` |
| 铁矿石 | `IZL.DCE` | `I2601.DCE` |
| 焦炭 | `JZL.DCE` | `J2601.DCE` |
| 焦煤 | `JMZL.DCE` | `JM2601.DCE` |
| 硅铁 | `SFZL.CZC` | `SF603.CZC` |
| 锰硅 | `SMZL.CZC` | `SM603.CZC` |

---

## 常用指标

| 指标 | 代码 | 参数 |
|------|------|------|
| 收盘价 | `ths_close_price_future` | 空 |
| 成交量 | `ths_vol_future` | 空 |
| 多头持仓 | `ths_long_position_future` | `日期,排名数` |
| 空头持仓 | `ths_short_position_future` | `日期,排名数` |
| MACD | `ths_macd_future` | `12,26,9` |
| KDJ | `ths_kdj_future` | `9,3,3` |
| RSI | `ths_rsi_future` | `14` |
| 布林带 | `ths_boll_future` | `20,2` |

---

## 期权指标

| 指标 | 代码 | 参数 |
|------|------|------|
| 总成交量 | `ths_option_total_volume_option` | 空 |
| 总持仓量 | `ths_option_total_oi_option` | 空 |
| 成交量PCR | `ths_option_total_volume_pcr_option` | 空 |
| 持仓量PCR | `ths_option_total_oi_pcr_option` | 空 |
| 隐含波动率 | `ths_implied_volatility_option` | 空 |
| 权利金 | `ths_close_price_option` | 空 |
| **交易保证金** | `ths_trade_deposit_option` | 空 |

**保证金查询示例**：
```python
THS_DS('I2605-C-540.DCE', 'ths_trade_deposit_option', '', '', '2026-03-14', '2026-04-14')
```

---

## 返回值处理

```python
result = THS_DS(...)

if result.errorcode != 0:
    print(f"错误: {result.errmsg}")
else:
    df = result.data           # DataFrame
    times = result.time        # 时间列表
    codes = result.thscode     # 合约列表
```

---

## 错误码速查

| 码 | 含义 |
|----|------|
| 0 | 成功 |
| -201 | 已登录 |
| -2 | 密码错误 |
| !=0 | 失败，查看errmsg |

---

## 日期格式

- 所有日期：`YYYY-MM-DD`
- 含时间：`YYYY-MM-DD HH:MM:SS`
- 郑商所月份：`603` = 2026年3月

---

## 限流配置

```python
# config/ifind_credentials.json
{
    "request_delay": 0.5  # 请求间隔（秒）
}
```
