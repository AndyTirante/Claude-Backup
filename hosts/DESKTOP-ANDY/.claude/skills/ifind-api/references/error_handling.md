# iFind API 错误处理指南

## 一、错误码速查表

### 1.1 登录相关错误

| 错误码 | 含义 | 可能原因 | 解决方案 |
|--------|------|---------|---------|
| `0` | 成功 | - | 正常流程 |
| `-201` | 重复登录 | 账号已在线 | 可继续使用，无需重新登录 |
| `-2` | 用户名或密码错误 | 账号或密码错误 | 检查配置文件 |
| `-100` | 连接失败 | 网络问题 | 检查网络连接 |
| `-101` | 超时 | 请求超时 | 增加超时时间 |

### 1.2 数据请求错误

当 `result.errorcode != 0` 时，通过 `result.errmsg` 获取具体错误信息。

| errmsg 关键词 | 含义 | 解决方案 |
|--------------|------|---------|
| `合约代码不存在` | 合约代码格式错误 | 检查合约代码格式 |
| `日期格式错误` | 日期参数格式不对 | 使用 YYYY-MM-DD 格式 |
| `指标代码无效` | 指标代码不存在 | 检查指标代码拼写 |
| `流量限额` | API流量用尽 | 换账号或等待 |
| `权限不足` | 账号无此数据权限 | 检查账号权限 |

---

## 二、常见错误场景与处理

### 2.1 登录失败

```python
from iFinDPy import THS_iFinDLogin

result = THS_iFinDLogin('jlzg006', 'Qwe95147')

if result == 0:
    print("✅ 登录成功")
elif result == -201:
    print("ℹ️ 已登录（重复登录），继续使用")
else:
    print(f"❌ 登录失败，错误码: {result}")
    # 尝试备用账号
    result2 = THS_iFinDLogin('jlkgcs001', '备用密码')
```

### 2.2 数据请求失败

```python
result = THS_DS(
    'RB2601.SHF',
    'ths_close_price_future',
    '',
    '',
    '2025-09-01',
    '2025-12-31'
)

if result.errorcode != 0:
    print(f"❌ 请求失败: {result.errmsg}")
    # 根据错误类型处理
    if '流量' in str(result.errmsg):
        print("流量已用尽，切换账号...")
    elif '合约' in str(result.errmsg):
        print("合约代码错误，检查格式...")
else:
    print("✅ 数据获取成功")
    df = result.data
```

### 2.3 返回数据为空

```python
result = THS_DS(...)

if result.errorcode == 0:
    df = result.data
    if df is None or df.empty:
        print("⚠️ 无数据返回，可能原因：")
        print("  1. 日期不在交易日内")
        print("  2. 合约已到期/未上市")
        print("  3. jsonparam日期与endtime不一致")
```

---

## 三、重试机制

### 3.1 基础重试装饰器

```python
import time
from functools import wraps

def retry_on_error(max_retries=3, delay=2):
    """数据请求重试装饰器"""
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            last_error = None
            for attempt in range(max_retries):
                try:
                    result = func(*args, **kwargs)

                    # 检查是否成功
                    if hasattr(result, 'errorcode'):
                        if result.errorcode == 0:
                            return result
                        elif result.errorcode == -201:
                            # 重复登录也算成功
                            return result
                        else:
                            last_error = result.errmsg
                    else:
                        return result

                except Exception as e:
                    last_error = str(e)

                # 重试前等待
                if attempt < max_retries - 1:
                    print(f"⚠️ 第{attempt+1}次尝试失败: {last_error}")
                    print(f"   {delay}秒后重试...")
                    time.sleep(delay)

            print(f"❌ 重试{max_retries}次后仍然失败: {last_error}")
            return None

        return wrapper
    return decorator


# 使用示例
@retry_on_error(max_retries=3, delay=3)
def download_data(thscode, indicator, start_date, end_date):
    return THS_DS(thscode, indicator, '', '', start_date, end_date)

result = download_data('RB2601.SHF', 'ths_close_price_future', '2025-09-01', '2025-12-31')
```

### 3.2 带账号切换的重试

```python
def download_with_fallback(thscode, indicator, start_date, end_date):
    """带账号切换的数据下载"""

    accounts = [
        {'username': 'jlzg006', 'password': 'Qwe95147'},
        {'username': 'jlkgcs001', 'password': '备用密码'},
    ]

    last_error = None

    for i, account in enumerate(accounts):
        try:
            # 登录
            login_result = THS_iFinDLogin(account['username'], account['password'])
            if login_result not in [0, -201]:
                print(f"❌ 账号{account['username']}登录失败")
                continue

            # 下载数据
            result = THS_DS(thscode, indicator, '', '', start_date, end_date)

            if result.errorcode == 0:
                print(f"✅ 数据获取成功 (账号: {account['username']})")
                return result
            else:
                print(f"⚠️ 账号{account['username']}数据请求失败: {result.errmsg}")

                # 如果是流量问题，切换账号
                if '流量' in str(result.errmsg):
                    print("流量用尽，切换账号...")
                    THS_iFinDLogout()
                    continue
                else:
                    return result

        except Exception as e:
            print(f"❌ 异常: {e}")
            last_error = e

    print(f"❌ 所有账号均失败: {last_error}")
    return None
```

---

## 四、日志记录

### 4.1 请求日志

```python
import logging
from datetime import datetime

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('ifind_api.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger(__name__)

def download_with_logging(thscode, indicator, start_date, end_date):
    """带日志记录的数据下载"""

    logger.info(f"开始下载: {thscode} | {indicator} | {start_date}~{end_date}")

    start_time = datetime.now()

    try:
        result = THS_DS(thscode, indicator, '', '', start_date, end_date)

        elapsed = (datetime.now() - start_time).total_seconds()

        if result.errorcode == 0:
            df = result.data
            logger.info(f"✅ 成功: {len(df)}行 | 耗时{elapsed:.1f}秒")
            return result
        else:
            logger.error(f"❌ 失败: {result.errmsg} | 耗时{elapsed:.1f}秒")
            return None

    except Exception as e:
        logger.exception(f"❌ 异常: {e}")
        return None
```

### 4.2 批量下载日志模板

```python
def batch_download_log(variety_code, results):
    """批量下载结果日志"""

    success_count = sum(1 for r in results if r is not None)
    total_count = len(results)

    print(f"\n{'='*50}")
    print(f"📊 {variety_code} 批量下载统计")
    print(f"{'='*50}")
    print(f"总请求数: {total_count}")
    print(f"成功: {success_count} ({success_count/total_count*100:.1f}%)")
    print(f"失败: {total_count - success_count}")
    print(f"{'='*50}")

    # 失败的详情
    for i, r in enumerate(results):
        if r is None or (hasattr(r, 'errorcode') and r.errorcode != 0):
            print(f"  ❌ 请求{i+1}失败")
```

---

## 五、超时与限流处理

### 5.1 设置请求超时

```python
import signal
import time

class TimeoutException(Exception):
    pass

def timeout_handler(signum, frame):
    raise TimeoutException("请求超时")

def download_with_timeout(thscode, indicator, start_date, end_date, timeout=60):
    """带超时控制的下载"""

    # 设置超时信号
    signal.signal(signal.SIGALRM, timeout_handler)
    signal.alarm(timeout)

    try:
        result = THS_DS(thscode, indicator, '', '', start_date, end_date)
        signal.alarm(0)  # 取消超时
        return result
    except TimeoutException:
        print(f"❌ 请求超时（{timeout}秒）")
        return None
```

### 5.2 限流处理

```python
import time
from collections import deque

class RateLimiter:
    """请求频率限制器"""

    def __init__(self, max_requests=10, time_window=1):
        """
        Args:
            max_requests: 时间窗口内最大请求数
            time_window: 时间窗口（秒）
        """
        self.max_requests = max_requests
        self.time_window = time_window
        self.requests = deque()

    def wait_if_needed(self):
        """如果超过限制则等待"""
        now = time.time()

        # 移除超时的请求记录
        while self.requests and self.requests[0] < now - self.time_window:
            self.requests.popleft()

        if len(self.requests) >= self.max_requests:
            # 需要等待
            sleep_time = self.time_window - (now - self.requests[0])
            print(f"⏳ 限流，等待{sleep_time:.1f}秒...")
            time.sleep(sleep_time)

        self.requests.append(time.time())


# 使用
limiter = RateLimiter(max_requests=10, time_window=1)

for contract in contracts:
    limiter.wait_if_needed()
    result = THS_DS(contract, 'ths_close_price_future', '', '', '2025-09-01', '2025-12-31')
    # 处理结果...
```

---

## 六、健康检查

```python
def health_check():
    """API健康检查"""

    print("🏥 iFind API 健康检查")
    print("-" * 40)

    checks = []

    # 1. 模块检查
    try:
        from iFinDPy import THS_iFinDLogin, THS_DS
        checks.append(("iFinDPy 模块", True, "OK"))
    except ImportError:
        checks.append(("iFinDPy 模块", False, "未安装"))
        return checks

    # 2. 登录检查
    result = THS_iFinDLogin('jlzg006', 'Qwe95147')
    if result in [0, -201]:
        checks.append(("主账号登录", True, "OK" if result == 0 else "已在线"))
    else:
        checks.append(("主账号登录", False, f"错误码:{result}"))

    # 3. 数据请求检查
    try:
        test_result = THS_DS('RB00.SHF', 'ths_close_price_future', '', '', '2025-12-31', '2025-12-31')
        if test_result.errorcode == 0:
            checks.append(("数据请求", True, "OK"))
        else:
            checks.append(("数据请求", False, test_result.errmsg))
    except Exception as e:
        checks.append(("数据请求", False, str(e)))

    # 4. 登出
    THS_iFinDLogout()

    # 打印结果
    for name, status, detail in checks:
        icon = "✅" if status else "❌"
        print(f"{icon} {name}: {detail}")

    return checks
```

---

## 七、错误恢复流程

```python
def robust_download(thscode, indicator, start_date, end_date):
    """健壮的数据下载流程"""

    print(f"📥 开始下载: {thscode}")

    # Step 1: 确保已登录
    login_result = THS_iFinDLogin('jlzg006', 'Qwe95147')
    if login_result not in [0, -201]:
        print(f"❌ 登录失败: {login_result}")
        return None

    # Step 2: 尝试下载
    result = THS_DS(thscode, indicator, '', '', start_date, end_date)

    # Step 3: 处理结果
    if result.errorcode == 0:
        print(f"✅ 下载成功")
        return result

    # Step 4: 错误处理
    error_msg = result.errmsg
    print(f"⚠️ 下载失败: {error_msg}")

    # 流量问题：切换账号
    if '流量' in error_msg:
        print("尝试切换账号...")
        THS_iFinDLogout()

        alt_result = THS_iFinDLogin('jlkgcs001', '备用密码')
        if alt_result in [0, -201]:
            result = THS_DS(thscode, indicator, '', '', start_date, end_date)
            if result.errorcode == 0:
                return result

    # 其他错误：记录并返回
    print(f"❌ 无法恢复的错误")
    return None
```
