---
name: option-strategy-analyst
description: 期权策略分析与盈亏测算 - 用于期权策略分析、P&L计算、盈亏平衡测算、交易策略制定、日频策略跟踪等场景。支持从数据库获取期权权利金数据，计算单腿、两腿、三腿期权策略的损益。用于需要分析期权组合盈亏、测算行权价选择、制定交易策略、每日策略推荐等工作。
---

# 期权策略分析师

## 概述

本skill用于期权策略的盈亏分析与测算。用户可以：
1. 从数据库获取期权权利金数据
2. 配置和计算各种期权策略的损益
3. 生成损益曲线和盈亏平衡点分析

## 核心功能

### 1. 数据库数据获取

从 `Quant_Data_Base.db` 的 `data_option` 表获取期权权利金数据：

```python
import sys
sys.path.insert(0, 'D:/0_QuantLab/0107_FuturesOptionData')
from Core.shared.database import OptionDatabase

def get_option_prices(variety_code, month, date=None):
    """获取期权权利金数据

    Args:
        variety_code: 品种代码 (RB/I/SF/SM)
        month: 到期月份 (1-12)
        date: 交易日期 (可选，默认最新)

    Returns:
        dict: {calls: {strike: price}, puts: {strike: price}}
    """
    db_path = 'D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db'

    with OptionDatabase(db_path) as db:
        # 查询看涨期权权利金
        call_df = db.query_option_data(
            variety_code=variety_code,
            indicator_codes=['ths_close_price_option'],
            start_date=date,
            end_date=date
        )

        # 查询看跌期权权利金
        put_df = db.query_option_data(
            variety_code=variety_code,
            indicator_codes=['ths_close_price_option'],
            start_date=date,
            end_date=date
        )

    # 解析数据
    calls = {}
    puts = {}
    # ... 解析逻辑，从contract_code中提取行权价

    return {'calls': calls, 'puts': puts}
```

### 2. 策略计算类结构

**基础类**：

```python
class OptionData:
    """期权数据类 - 存储权利金"""
    def __init__(self, calls=None, puts=None):
        self.calls = calls or {}
        self.puts = puts or {}

    def get_call(self, strike):
        return self.calls.get(strike, 0)

    def get_put(self, strike):
        return self.puts.get(strike, 0)


class Strategy(ABC):
    """策略基类"""
    def __init__(self, name):
        self.name = name

    @abstractmethod
    def calc_pnl(self, price):
        """计算给定标的价格下的损益"""
        pass

    def get_pnl_curve(self, prices):
        return np.array([self.calc_pnl(p) for p in prices])
```

**单腿策略**：

| 策略类 | 说明 | 损益计算 |
|--------|------|----------|
| LongCall | 买入看涨期权 | max(price - strike, 0) - premium |
| ShortCall | 卖出看涨期权 | premium - max(price - strike, 0) |
| LongPut | 买入看跌期权 | max(strike - price, 0) - premium |
| ShortPut | 卖出看跌期权 | premium - max(strike - price, 0) |
| LongFuture | 期货多单 | price - entry_price |
| ShortFuture | 期货空单 | entry_price - price |

**两腿策略**：

| 策略类 | 说明 | 损益计算 |
|--------|------|----------|
| BullCallSpread | 牛市看涨价差 | **(max(S-K_low,0) - max(S-K_high,0)) - net_premium**（⚠️ 必须减净权利金） |
| BearPutSpread | 熊市看跌价差 | (max(K_high-S,0) - max(K_low-S,0)) - net_premium |
| CoveredCall | 备兑看涨 | (price - future_price) + (call_premium - max(price - strike, 0)) |
| ProtectivePut | 保护性看跌 | (price - future_price) + (max(strike - price, 0) - put_premium) |

> **BullCallSpread 详细计算**：净成本 = C(K_low) - C(K_high)；盈亏 = (max(S-K_low,0) - max(S-K_high,0)) - 净成本
> - 若净成本 > 0（买低卖高），则最大亏损 = 净成本
> - 若净成本 < 0（买高卖低，相当于熊市价差），则最大收益 = |净成本|

**三腿策略**：

| 策略类 | 说明 |
|--------|------|
| ButterflySpread | 蝶式价差 |
| IronButterfly | 铁蝶式价差 |

### 3. 策略管理器

```python
class StrategyManager:
    """策略管理器"""
    def __init__(self):
        self.data = OptionData()
        self.strategies = []

    def add(self, strategy):
        self.strategies.append(strategy)

    def print_pnl_table(self, price_range=None):
        """打印损益表"""
        pass

    def get_pnl_json(self, price_range=None):
        """返回JSON格式的损益数据"""
        pass
```

## 使用示例

### 示例1：计算牛市价差损益

```python
# 获取数据
data = get_option_prices('RB', 3, '2026-03-25')

# 创建策略管理器
manager = StrategyManager()
manager.data = OptionData(data['calls'], data['puts'])

# 牛市价差：买入C3200 + 卖出C3300
strike_low = 3200
strike_high = 3300
call_low = data['calls'].get(strike_low, 0)
call_high = data['calls'].get(strike_high, 0)

spread = BullCallSpread(strike_low, strike_high, call_low, call_high)
manager.add(spread)

# 计算损益
prices = [3000, 3100, 3200, 3300, 3400]
for p in prices:
    pnl = spread.calc_pnl(p)
    print(f"价格 {p}: 损益 {pnl:.1f}")
```

### 示例2：多策略对比

```python
manager = StrategyManager()
manager.data = OptionData(calls, puts)

# 添加多个策略进行对比
manager.add(LongCall(3200, calls[3200]))
manager.add(BullCallSpread(3200, 3300, calls[3200], calls[3300]))
manager.add(CoveredCall(3200, 3300, calls[3300]))

# 绘制对比图
manager.draw_pnl_chart()
```

## 数据表说明

### data_option 表结构

| 字段 | 类型 | 说明 |
|------|------|------|
| variety_code | TEXT | 品种代码 (RB/I/SF/SM) |
| contract_code | TEXT | 合约代码 (如RB2605C3300.SHF) |
| time | DATE | 交易日期 |
| indicator_code | TEXT | 指标代码 |
| value | REAL | 指标值 |

### 关键指标代码

| 指标代码 | 说明 |
|----------|------|
| ths_close_price_option | 期权收盘价/权利金 |
| ths_option_total_volume_option | 成交量 |
| ths_option_total_oi_option | 持仓量 |
| ths_option_total_volume_pcr_option | 成交量PCR |

## 三、晨会策略版报告模板

生成晨会策略报告时，**优先级表排第一的策略 → 对应章节也要排第一**，两者顺序必须完全一致。

### 报告标准结构

```markdown
## 一、综合策略优先级总表

### 最优先执行（核心策略）
> 核心结论段落（1-2句说明整体格局）

| 优先级 | 品种 | 策略 | 核心参数 | 理由 |
| --- | --- | --- | --- | --- |
| **★** | XXX | **策略名** | **核心参数** | **一句话理由** |

### 重点参考策略
| 优先级 | 品种 | 策略 | 核心参数 | 理由 |
| --- | --- | --- | --- | --- |

---

## 二、核心策略：XXX（★★★★★ 最优先）

> 标的 + 备注（如：RB2610无期权数据，使用RB2606）

### 2.1 策略架构

#### 上下边界连接逻辑
| 边界类型 | 价位 | 逻辑 |
| --- | --- | --- |

#### 策略运行情况
**操作**：买入/卖出 ... = 净支出/收入 X 元/吨

| 情景 | 期末标的价格/价差 | max/内在值 | PnL（元/吨） | 状态 |
| --- | --- | --- | --- | --- |

- 最大收益：
- 最大亏损：
- 盈亏比：
- BEP（若有）：

---

## 三、重点参考策略一：XXX（★★★）

（同上结构）

---

## 四、各品种完整数据参考

### XXX
| 行权价 | Call | Put | 说明 |
| --- | --- | --- | --- |

---

## 五、风险提示
```

### 各品种章节排列顺序规则

> 优先级表中出现的品种顺序 = 对应章节的排列顺序

| 优先级表顺序 | 章节编号 |
| --- | --- |
| 螺纹钢为核心 | 二 → 螺纹钢 |
| 焦煤为参考1 | 三 → 焦煤9-1反套 |
| 焦煤为参考2 | 四 → 焦煤做多 |
| 铁矿 | 五 → 铁矿 |
| 焦炭 | 六 → 焦炭 |
| 合金 | 七 → 合金 |

---

## 四、生成前核查清单

**每次生成报告前，必须逐项核对以下内容：**

### 4.1 策略方向核查

| 检查项 | 操作 |
| --- | --- |
| **正套 vs 反套** | 9-1正套 = 买JM09+卖JM01（价差收窄盈利）；9-1反套 = 卖JM09+买JM01（价差走扩盈利） |
| **价差走向** | 确认"走扩"还是"收窄"对应盈利/亏损方向 |
| **JM替代问题** | 标准9-1 = JM09-JM01；若用JM05替代JM01，结构不同（+148.5 vs -217.5），方向相反，**必须标注** |
| **做多价差 vs 做空价差** | 买入近月+卖出远月 = 做多价差；卖出近月+买入远月 = 做空价差 |

### 4.2 盈亏计算核查

| 检查项 | 操作 |
| --- | --- |
| **净权利金必须扣除** | 两腿及以上策略 P&L = 内在价值差 - **净**权利金（买腿花钱，卖腿收钱） |
| **ShortPut BEP** | BEP = K - premium（卖出看跌 → 跌破K-prm才亏损） |
| **ShortCall BEP** | BEP = K + premium（卖出看涨 → 涨破K+prm才亏损） |
| **牛市价差净成本** | 净成本 = 买低行权价Call价格 - 卖高行权价Call价格（>0为净支出） |
| **每组盈亏单位** | 期货套利：元/组；期权单腿：元/吨 |

### 4.3 数据核查

| 检查项 | 操作 |
| --- | --- |
| **各品种数据日期** | 不同品种可能数据日期不同（如SM最新只有4-10，JM2701最新只有3-18），**必须分别注明** |
| **行权价数据是否存在** | 有 → 写实测值；无 → 标注"按性质估算"或"数据缺失" |
| **合约代码核实** | 用数据库实际查到的合约代码；RB2610无期权 → 用RB2606，并注明 |
| **估算值处理** | 超出数据范围的行权价，按性质估算后**必须标注**，不要当实测值使用 |
| **期货价格来源** | 从 `data_future` 表的 `ths_close_price_future` 查询，不要从 `ths_underlying_close_option`（可能只返回个别合约值） |

### 4.4 报告结构核查

| 检查项 | 操作 |
| --- | --- |
| **优先级表 vs 章节顺序** | 表里排第一 → 对应章节也排第一 |
| **边界表 → P&L表** | 每个策略必须先给"上下边界连接逻辑"表，再给"策略运行情况"情景表 |
| **评级星级一致性** | 优先级表用 ★/S/A/B/C；章节标题用 ★★★；两者对应关系要一致 |
| **跨月组合突出显示** | 螺纹钢等跨月组合策略，应以**组合为主段落**，ShortPut/ShortCall作为子节 |

---

## 五、本次犯过的错误案例记录

> 记录历次生成策略报告时出现的具体错误，供后续参考，避免重复犯错。

### 5.1 策略方向写反（最严重）

**事件**：2026-04-14 晨会策略报告，焦煤9-1反套策略方向全部写反。

| 错误内容 | 正确内容 |
| --- | --- |
| 标题写"9-1正套" | 应为"9-1**反套**" |
| 驱动逻辑写"价差向0收窄则盈利" | 反套 = 卖近月+买远月 = **价差走扩才盈利** |
| 表格中"价差收窄盈利" | 应为"价差**走扩**盈利" |
| 用JM2605替代JM01做9-1 | 标准9-1 = JM09 - JM01 = -217.5（反向结构），方向与JM05完全不同 |

**根因**：混淆了"正套"（买近卖远=价差收窄盈利）和"反套"（卖近买远=价差走扩盈利）的定义。

**正确判断方法**：
```
第一步：确认是做多价差还是做空价差
  - 买近月+卖远月 → 做多价差 → 价差收窄盈利 → 正套
  - 卖近月+买远月 → 做空价差 → 价差走扩盈利 → 反套

第二步：确认当前价差方向
  - 若价差为负（反向市场，如JM09<JM01=-217.5）
  - 做空价差（反套）= 赌负值继续变大（走扩），而非收窄到0

第三步：写完后再核对一遍
  - 把"假设期末价差变为XX，套利组合净盈亏是多少"手算一遍
```

### 5.2 盈亏计算漏扣净权利金

**事件**：BullCallSpread的P&L表只写了`max(S-K1,0)-max(S-K2,0)`部分，漏掉了减去净权利金。

| 错误写法 | 正确写法 |
| --- | --- |
| PnL = max(S-K1,0) - max(S-K2,0)（内在价值差） | **PnL = (max(S-K1,0) - max(S-K2,0)) - net_premium** |
| 结果：期末S=1400时，写+200 | 正确：期末S=1400时，200 - 51.8 = **+148.2** |

**根因**：两腿及以上策略，计算内在价值差后忘记减净权利金（买腿花钱，卖腿收钱）。

### 5.3 数据日期不一致未标注

**事件**：2026-04-14报告中，SM606数据实际只有4-10，但文中未明确标注。

| 错误 | 正确 |
| --- | --- |
| 各品种统一写"2026-04-13收盘" | **SM = 2026-04-10收盘（数据缺失）** |
| JM2701期权 = 有数据（实际无） | **JM2701期权仅4合约，最新2026-03-18，标注"以期货为主"** |

**根因**：未在查询数据后逐品种核对数据日期范围。

### 5.4 合约代码未核实

| 错误 | 正确 |
| --- | --- |
| 螺纹钢远月ShortCall写"RB2610" | RB2610期权数据为空，**应使用RB2606**，并在文中注明 |
| JM01（JM2701）期权数据"有" | 仅有4合约（行权价1160/1200），无2026-04-13数据 |

**根因**：在写报告前没有实际查询数据库，直接根据习惯写法填入了推测的合约代码。

### 5.5 报告结构优先级不一致

| 错误 | 正确 |
| --- | --- |
| 优先级表写"焦煤为核心"，但章节顺序把螺纹钢排第一 | 优先级表排第一的策略 → 对应章节排第一 |
| 螺纹钢策略：先写单腿ShortPut、ShortCall，组合作为子节 | **以跨月组合为主段落**，单腿作为子节4.1/4.2 |

---

## 六、数据库查询补充说明

### 6.1 各品种数据日期覆盖范围

> 查询结果（截至2026-04-14）：各品种数据日期不一致，生成报告前必须分别查询

| 品种 | 最新期权数据日期 | 备注 |
| --- | --- | --- |
| RB（螺纹钢） | 2026-04-13 | 完整 |
| I（铁矿石） | 2026-04-13 | 完整 |
| SF（硅铁） | 2026-04-13 | 完整 |
| SM（锰硅） | **2026-04-10** | ⚠️ 4-13数据缺失 |
| JM（焦煤） | 2026-04-13 | ⚠️ JM2701（JM01）仅2026-03-18有数据 |
| J（焦炭） | 无期权 | 纯期货策略 |

### 6.2 期货价格查询

期货收盘价从 `data_future` 表查询：

```python
import sqlite3
conn = sqlite3.connect('D:/0_QuantLab/0107_FuturesOptionData/Quant_Data_Base.db')
cursor = conn.cursor()

cursor.execute('''
    SELECT contract_code, value FROM data_future
    WHERE indicator_code = "ths_close_price_future"
    AND time = "2026-04-13"
    AND contract_code LIKE "%JM%"
    ORDER BY contract_code
''')
for r in cursor.fetchall():
    print(r)
# ('JM2605.DCE', 1066.0)
# ('JM2609.DCE', 1214.5)
# ('JM2701.DCE', 1432.0)
```

> 不要从 `data_option` 表的 `ths_underlying_close_option` 查询期货价格，该字段只返回个别合约的值，不完整。

### 6.3 行权价数据存在性检查

```python
# 检查某合约是否有某行权价的数据
cursor.execute('''
    SELECT COUNT(*) FROM data_option
    WHERE variety_code = "JM"
    AND contract_code = "JM2609-C-1440.DCE"
    AND indicator_code = "ths_close_price_option"
''')
count = cursor.fetchone()[0]
if count == 0:
    print("1440行权价无数据，按性质估算")
```

---

## 注意事项

### 策略方向（最容易出错）

1. **正套 vs 反套**：
   - 9-1 **正套** = 买 JM09 + 卖 JM01 = 做多价差 → 价差**收窄**盈利
   - 9-1 **反套** = 卖 JM09 + 买 JM01 = 做空价差 → 价差**走扩**盈利
   - **必须先确认当前价差方向**（JM09-JM01=正数→正向市场；为负数→反向市场）

2. **盈亏计算必须扣净权利金**：
   - 两腿及以上策略：PnL = 内在价值差 - **净**权利金（买腿花钱，卖腿收钱）
   - BullCallSpread 净成本 = C(K_low) - C(K_high)；PnL = (max(S-K_low,0) - max(S-K_high,0)) - 净成本
   - ShortCall BEP = K + premium；ShortPut BEP = K - premium

3. **数据日期必须逐品种核对**：不同品种最新数据日期可能不同（见第六节6.1），不得统一写同一个日期

4. **行权价估算必须标注**：超出数据范围的行权价，估算后必须注明"按性质估算"，不得当实测值使用

5. **合约代码必须实际查询**：RB2610/RM2610/JM2701 等远月合约，期权数据可能为空，必须从数据库实际查询确认

6. **报告优先级顺序**：优先级表排第一的策略 → 对应章节也必须排第一，两者顺序完全一致

7. **跨月组合优先显示**：螺纹钢等跨月组合策略，以**组合为主段落**，单腿作为子节

---

## 扩展策略

如需添加更多策略，可以继承对应的基类：

```python
class CustomStrategy(TwoLegStrategy):
    """自定义两腿策略"""
    def __init__(self, param1, param2):
        super().__init__("Custom Strategy")
        # 初始化参数

    def calc_pnl(self, price):
        # 实现损益计算逻辑
        pass
```

## 相关文件

- 现有策略代码: `.App\Trade\期权策略\Scripts\option_strategies.py`
- 数据库模块: `Core\shared\database.py`
- 数据库初始化: `.DataBase\init_database.py`
