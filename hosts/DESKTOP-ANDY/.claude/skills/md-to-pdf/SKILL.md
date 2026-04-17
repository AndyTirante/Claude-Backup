---
name: md-to-pdf
description: Markdown转PDF技能 — 将markdown文件转换为专业PDF。当用户说"转PDF"、"生成PDF"、"导出PDF"、"转制成PDF"时触发。支持指定文件路径或当前工作目录下的markdown文件。
---

# Markdown 转 PDF

## 概述

将 markdown 文件转换为带专业样式的 PDF 文档。使用 Chrome/Edge 浏览器 headless 模式渲染，确保中文、表格、代码块等元素显示正确。

---

## 触发条件

用户提到以下关键词时自动执行：
- "转 PDF"、"生成 PDF"、"导出 PDF"、"转制成 PDF"
- 用户提供了 `.md` 文件路径

---

## 执行流程

### Step 1 — 确定文件路径

**优先使用用户指定的文件路径。** 若用户只说"转PDF"而未指定文件，根据当前上下文推断：

1. 检查当前工作目录（`D:\0_QuantLab\0331_LocalKnowledge`）
2. 查找最新修改的 markdown 文件
3. 常见位置：`Obsidian_LocalKnowledge/02-市场跟踪/会议纪要/*.md`

### Step 2 — 执行转换脚本

转换脚本位于：

```
D:\0_QuantLab\0331_LocalKnowledge\.test\md_to_pdf_v5.py
```

**调用方式：**

```bash
python "D:\0_QuantLab\0331_LocalKnowledge\.test\md_to_pdf_v5.py" <输入md路径> [输出pdf路径]
```

- 若不指定输出路径，PDF 保存在 md 文件同目录下，文件名相同
- 若不指定输入路径，脚本使用默认路径（晨会纪要汇报版）

**参数说明：**

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `<输入md路径>` | markdown 文件完整路径 | 汇报版晨会纪要 |
| `[输出pdf路径]` | 输出 PDF 完整路径 | md 同目录同名 .pdf |

### Step 3 — 确认生成成功

检查返回信息中的文件大小：
- 正常范围：200KB ~ 2MB
- 异常：< 50KB（可能为空文件或渲染失败）

### Step 4 — 自动打开 PDF

转换成功后，自动用默认 PDF 阅读器打开文件：

```bash
start "" "PDF完整路径"
```

---

## 排版规范

| 元素 | 样式 |
|------|------|
| 主标题 | 深蓝 `#1a3a5c`，左加粗边框 |
| 二级标题 | 深蓝左加竖线边框 |
| 表格表头 | 深蓝背景，白色文字 |
| 表格正文 | 交替行背景色（白/浅蓝） |
| 重点内容 | 橙红色粗体 `color:#b03000` |
| 代码块 | 灰色背景，Consolas 字体 |
| 页脚 | 文档信息 + 更新日期 |

---

## 示例

### 示例1：指定文件路径

**用户输入：**
> 把 `D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\02-市场跟踪\会议纪要\各品种价格边界与策略要点.md` 转成 PDF

**执行：**
```bash
python "D:\0_QuantLab\0331_LocalKnowledge\.test\md_to_pdf_v5.py" "D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\02-市场跟踪\会议纪要\各品种价格边界与策略要点.md" "D:\0_QuantLab\0331_LocalKnowledge\Obsidian_LocalKnowledge\02-市场跟踪\会议纪要\各品种价格边界与策略要点.pdf"
```

### 示例2：仅指定输入路径，输出同目录

**用户输入：**
> 把这个文件转PDF

（当前已读取某 .md 文件）

**执行：**
```bash
python "D:\0_QuantLab\0331_LocalKnowledge\.test\md_to_pdf_v5.py" "<该文件完整路径>"
```

PDF 输出至同目录：`xxx.pdf`

---

## 依赖要求

- Python 3.x（Anaconda 环境）
- `markdown` 库：`pip install markdown`
- Chrome 或 Edge 浏览器（Windows）
- 脚本已内置字体Fallback，中文显示无问题

---

## 常见问题

| 问题 | 原因 | 解决 |
|------|------|------|
| "未找到Chrome或Edge" | 浏览器未安装或路径不对 | 安装 Chrome/Edge 或修改脚本中的 `chrome_paths` |
| PDF 生成但为空 | Chrome headless 渲染失败 | 检查 HTML 文件是否正常 |
| 中文显示为方块 | 字体缺失 | 脚本已注册微软雅黑/黑体/宋体，大部分 Windows 自带 |
| 表格跨页断裂 | 表格较大 | CSS `page-break-inside: avoid` 已设置，可适当拆分长表格 |

---

## 脚本维护

若需要调整 PDF 样式，修改脚本中的 `css_style` 变量：

- `body font-size` → 全局字号
- `@page size/margin` → 页面尺寸和边距
- `table` → 表格整体样式
- `thead tr` → 表头背景色
- `strong` → 重点内容颜色

脚本位置：`D:\0_QuantLab\0331_LocalKnowledge\.test\md_to_pdf_v5.py`
