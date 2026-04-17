# 合约代码格式详解

## 一、期货合约代码

### 1.1 交易所后缀

| 交易所 | 全称 | 后缀 | 示例 |
|--------|------|------|------|
| 上海期货 | SHF / SHFE | `.SHF` | `RB2601.SHF` |
| 大连商品 | DCE | `.DCE` | `I2601.DCE` |
| 郑州商品 | CZC / CZCE | `.CZC` | `SF601.CZC` |

> ⚠️ 注意：后缀是 `.SHF`/`.DCE`/`.CZC`，不是 `.SHFE`/`.DCE`/`.CZCE`

### 1.2 主力合约命名

#### 格式1：ZL后缀（推荐）

```
{品种代码}ZL.{交易所}
```

| 品种 | 代码 | 说明 |
|------|------|------|
| 螺纹钢 | `RBZL.SHF` | 螺纹钢主力连续 |
| 热卷 | `HCZL.SHF` | 热卷主力连续 |
| 铁矿石 | `IZL.DCE` | 铁矿主力连续 |

#### 格式2：00后缀

```
{品种代码}00.{交易所}
```

| 品种 | 代码 | 说明 |
|------|------|------|
| 螺纹钢 | `RB00.SHF` | 螺纹钢主力 |
| 热卷 | `HC00.SHF` | 热卷主力 |
| 铁矿石 | `I00.DCE` | 铁矿主力 |

### 1.3 具体合约命名

#### 上期所（SHF）

```
{品种}{YYMM}.SHF
```

| 合约 | 代码 | 说明 |
|------|------|------|
| 螺纹钢2026年1月 | `RB2601.SHF` | 年份后两位+月份 |
| 热卷2026年5月 | `HC2605.SHF` | |
| 螺纹钢2026年10月 | `RB2610.SHF` | |
| 橡胶2026年4月 | `RU2604.SHF` | |

#### 大商所（DCE）

```
{品种}{YYMM}.DCE
```

| 合约 | 代码 | 说明 |
|------|------|------|
| 铁矿石2026年1月 | `I2601.DCE` | 年份后两位+月份 |
| 焦炭2026年1月 | `J2601.DCE` | |
| 焦煤2026年1月 | `JM2601.DCE` | |
| 豆粕2026年5月 | `M2605.DCE` | |

#### 郑商所（CZC）

```
{品种}{YMM}.CZC
```

| 合约 | 代码 | 说明 |
|------|------|------|
| 硅铁2026年3月 | `SF603.CZC` | 年份最后一位+两位月份 |
| 锰硅2026年3月 | `SM603.CZC` | |
| 硅铁2026年5月 | `SF605.CZC` | |
| PTA2026年5月 | `TA605.CZC` | |

> ⚠️ 郑商所特殊：月份用1位年份+2位月份，如603表示2026年3月

### 1.4 合约代码对照表

#### 黑色系期货

| 品种 | 主力连续 | 具体合约示例 | 交易所 |
|------|---------|-------------|--------|
| 螺纹钢 | `RBZL.SHF` / `RB00.SHF` | `RB2601.SHF` | SHF |
| 热卷 | `HCZL.SHF` / `HC00.SHF` | `HC2601.SHF` | SHF |
| 线材 | `WIZL.SHF` | `WI2601.SHF` | SHF |
| 铁矿石 | `IZL.DCE` / `I00.DCE` | `I2601.DCE` | DCE |
| 焦炭 | `JZL.DCE` / `J00.DCE` | `J2601.DCE` | DCE |
| 焦煤 | `JMZL.DCE` / `JM00.DCE` | `JM2601.DCE` | DCE |
| 硅铁 | `SFZL.CZC` / `SF00.CZC` | `SF603.CZC` | CZC |
| 锰硅 | `SMZL.CZC` / `SM00.CZC` | `SM603.CZC` | CZC |

---

## 二、期权合约代码

### 2.1 合约代码结构

```
标的代码 + 到期月份 + C/P + 行权价 + .交易所
```

### 2.2 各交易所格式

#### 上期所（SHF）- 格式A

```
{品种}{YYMM}C{行权价}.SHF
```

**螺纹钢期权示例**：

| 行权价 | 2026年1月(C) | 2026年1月(P) |
|--------|-------------|-------------|
| 3100 | `RB2601C3100.SHF` | `RB2601P3100.SHF` |
| 3200 | `RB2601C3200.SHF` | `RB2601P3200.SHF` |
| 3300 | `RB2601C3300.SHF` | `RB2601P3300.SHF` |

#### 大商所（DCE）- 格式B（带横杠）

```
{品种}{YYMM}-C-{行权价}.DCE
{品种}{YYMM}-P-{行权价}.DCE
```

**铁矿石期权示例**：

| 行权价 | 2026年1月(C) | 2026年1月(P) |
|--------|-------------|-------------|
| 540 | `I2601-C-540.DCE` | `I2601-P-540.DCE` |
| 550 | `I2601-C-550.DCE` | `I2601-P-550.DCE` |
| 560 | `I2601-C-560.DCE` | `I2601-P-560.DCE` |

#### 郑商所（CZC）- 格式C（1位年份）

```
{品种}{YMM}C{行权价}.CZC
{品种}{YMM}P{行权价}.CZC
```

**硅铁期权示例**：

| 行权价 | 2026年3月(C) | 2026年3月(P) |
|--------|-------------|-------------|
| 5000 | `SF603C5000.CZC` | `SF603P5000.CZC` |
| 5100 | `SF603C5100.CZC` | `SF603P5100.CZC` |
| 5200 | `SF603C5200.CZC` | `SF603P5200.CZC` |

### 2.3 期权合约格式对比

| 交易所 | 看涨格式 | 看跌格式 | 特殊说明 |
|--------|---------|---------|---------|
| 上期所(SHF) | `RB2601C3300.SHF` | `RB2601P3300.SHF` | C/P后直接跟行权价 |
| 大商所(DCE) | `I2601-C-540.DCE` | `I2601-P-540.DCE` | C/P与行权价间有横杠 |
| 郑商所(CZC) | `SF603C5100.CZC` | `SF603P5100.CZC` | 年份用1位+2位月份 |

### 2.4 行权价间距规则

| 品种 | 交易所 | 行权价间距 | 覆盖范围 |
|------|--------|----------|---------|
| 螺纹钢 | SHF | 50元/吨 | ATM±10档 |
| 热卷 | SHF | 50元/吨 | ATM±10档 |
| 铁矿石 | DCE | 10元/吨 | ATM±10档 |
| 焦炭 | DCE | 50元/吨 | ATM±10档 |
| 焦煤 | DCE | 10元/吨 | ATM±10档 |
| 硅铁 | CZC | 100元/吨 | ATM±10档 |
| 锰硅 | CZC | 50元/吨 | ATM±10档 |

---

## 三、自动生成合约代码

### 3.1 Python 生成示例

```python
from datetime import datetime

def generate_option_codes(variety_code, underlying_month, exchange, strike, num_strikes=11):
    """
    生成期权合约代码列表

    Args:
        variety_code: 品种代码，如 'RB', 'I', 'SF'
        underlying_month: 标的月份，如 '2601'
        exchange: 交易所后缀，如 '.SHF', '.DCE', '.CZC'
        strike: 核心行权价
        num_strikes: 生成档位数（默认11档：ATM±5）

    Returns:
        合约代码列表
    """
    codes = []

    # 螺纹钢/热卷：间距50
    if variety_code in ['RB', 'HC']:
        gap = 50
    # 铁矿石/焦煤：间距10
    elif variety_code in ['I', 'JM']:
        gap = 10
    # 焦炭：间距50
    elif variety_code == 'J':
        gap = 50
    # 硅铁/锰硅：间距100
    elif variety_code in ['SF', 'SM']:
        gap = 100
    else:
        gap = 10

    # 郑商所用1位年份
    if exchange == '.CZC':
        year_digit = underlying_month[0]  # '6' from '2601'
        month_2digit = underlying_month[1:]  # '01' from '2601'
        base_month = year_digit + month_2digit  # '601'
    else:
        base_month = underlying_month

    # 生成档位
    offset = num_strikes // 2  # 5

    if exchange == '.DCE':
        # 大商所格式需要横杠
        for i in range(-offset, offset + 1):
            s = strike + i * gap
            call_code = f"{variety_code}{base_month}-C-{s}{exchange}"
            put_code = f"{variety_code}{base_month}-P-{s}{exchange}"
            codes.extend([call_code, put_code])
    else:
        # 上期所/郑商所格式
        for i in range(-offset, offset + 1):
            s = strike + i * gap
            call_code = f"{variety_code}{base_month}C{s}{exchange}"
            put_code = f"{variety_code}{base_month}P{s}{exchange}"
            codes.extend([call_code, put_code])

    return codes


# 示例：生成螺纹钢期权合约
rb_codes = generate_option_codes(
    variety_code='RB',
    underlying_month='2601',
    exchange='.SHF',
    strike=3300,
    num_strikes=11
)
print("螺纹钢期权合约:")
for code in rb_codes:
    print(f"  {code}")
```

### 3.2 项目中的合约生成器

项目使用 `Core/option/contract_generator.py` 自动生成合约代码：

```python
from Core.option.contract_generator import ContractGenerator

gen = ContractGenerator()

# 生成螺纹钢期权合约
rb_contracts = gen.generate_option_contracts(
    variety_code='RB',
    core_strike=3300,  # ATM附近行权价
    num_strikes=11     # ATM±5档
)
# 输出: ['RB2601C3050.SHF', 'RB2601P3050.SHF', ...]

# 生成铁矿石期权合约
i_contracts = gen.generate_option_contracts(
    variety_code='I',
    core_strike=540,
    exchange='.DCE'
)
# 输出: ['I2601-C-510.DCE', 'I2601-P-510.DCE', ...]
```

---

## 四、数据库中的合约代码

### 4.1 注意事项

1. **后缀格式**：数据库中使用 `.SHF` / `.DCE` / `.CZC`
2. **主力合约**：使用 `XXZL.SHF` 或 `XX00.SHF` 格式
3. **郑商所**：使用 `SF603` 而非 `SF2603`

### 4.2 常见错误

```python
# ❌ 错误格式
'RB2601'           # 缺少交易所后缀
'RBZL'             # 缺少交易所后缀
'RBZL.SHFE'        # 后缀错误（SHFE不是标准后缀）
'I2601.DCEE'       # 拼写错误
'SF2603.SHF'       # 郑商所用了上期所格式

# ✅ 正确格式
'RB2601.SHF'       # 螺纹钢2601合约
'RBZL.SHF'         # 螺纹钢主力
'I2601.DCE'        # 铁矿石2601合约
'IZL.DCE'          # 铁矿主力
'SF603.CZC'        # 硅铁2603合约
'SFZL.CZC'         # 硅铁主力
```
