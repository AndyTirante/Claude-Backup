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
| BullCallSpread | 牛市看涨价差 | (max(price - strike_low, 0) - max(price - strike_high, 0)) - net_premium |
| BearPutSpread | 熊市看跌价差 | (max(strike_high - price, 0) - max(strike_low - price, 0)) - net_premium |
| CoveredCall | 备兑看涨 | (price - future_price) + (call_premium - max(price - strike, 0)) |
| ProtectivePut | 保护性看跌 | (price - future_price) + (max(strike - price, 0) - put_premium) |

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

## 注意事项

1. **行权价解析**: 从合约代码中提取行权价（如RB2605C3300.SHF → 3300）
2. **合约代码格式**: 上期所格式为 `RB2605C3300.SHF`，大商所为 `I2605-C-540.DCE`
3. **月份转换**: 需根据到期月份生成对应合约代码
4. **数据库路径**: 项目数据库位于 `D:\0_QuantLab\0107_FuturesOptionData\Quant_Data_Base.db`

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
