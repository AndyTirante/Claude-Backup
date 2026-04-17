# PPT-html-slides 工作流

> 基于"Claude Code 黑色商品研究应用指南"实战经验沉淀
> 整理时间：2026-04-10
> 适用场景：生成金融/大宗商品研究报告风格的 HTML 幻灯片演示

---

## Trigger 指令

触发以下任一指令时调用本 Skill：

- "做幻灯片"
- "做报告"
- "生成 HTML 演示"
- "做成 PPT"
- "做成演示文稿"
- "PPT-html-slides"
- "幻灯片工作流"

---

## 一、设计原则

### 核心原则
1. **展示思路和方案，不展示技术细节** — 受众是业务人员，不需要代码/参数细节
2. **内容卡片化、结构化** — 用 2×2 卡片、流程图、表格代替大段文字
3. **每页一个信息层次** — 标题 → 副标题 → 导航 → 内容，拒绝堆砌
4. **先整体后细节** — 先确认章节结构和内容导航，再逐页实现

### 不要做的事
- 避免大段代码块（保留关键调用示例即可）
- 避免技术参数细节（THS_DS 参数、数据库表名字段名等）
- 避免多层级嵌套表格
- 避免每页超过 3 种视觉元素

---

## 二、Electric Studio 主题规范

### 色彩系统
```css
:root {
    --bg-dark: #0a0a0a;
    --bg-panel-dark: #111827;
    --bg-panel-light: #ffffff;
    --accent-blue: #4361ee;
    --accent-blue-light: #5a7ff7;
    --text-dark: #0a0a0a;
    --text-light: #ffffff;
    --text-secondary: #9ca3af;
    --border-dark: rgba(255,255,255,0.08);
    --card-dark-bg: #1a2035;
    --shadow-dark: rgba(0,0,0,0.4);
    --shadow-light: rgba(67,97,238,0.15);
}
```

### 字体系统（必须用 clamp()）
```css
--font-main: 'Manrope', sans-serif;
--title-size: clamp(2rem, 6vw, 5rem);
--h1-size: clamp(1.75rem, 5vw, 4rem);
--h2-size: clamp(1.4rem, 3.5vw, 2.8rem);
--h3-size: clamp(1.1rem, 2.2vw, 1.8rem);
--body-size: clamp(0.9rem, 1.8vw, 1.3rem);
--small-size: clamp(0.8rem, 1.4vw, 1.1rem);
--label-size: clamp(0.7rem, 1.1vw, 0.95rem);

--slide-padding: clamp(1.8rem, 5vw, 5rem);
--content-gap: clamp(1rem, 2vw, 2rem);
--element-gap: clamp(0.4rem, 1vw, 1rem);
```

### 全局样式片段（复制到 HTML head）
```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
:root {
    --bg-dark: #0a0a0a;
    --bg-panel-dark: #111827;
    --accent-blue: #4361ee;
    --accent-blue-light: #5a7ff7;
    --text-light: #ffffff;
    --text-secondary: #9ca3af;
    --border-dark: rgba(255,255,255,0.08);
    --card-dark-bg: #1a2035;
    --font-main: 'Manrope', sans-serif;
    --h2-size: clamp(1.4rem, 3.5vw, 2.8rem);
    --h3-size: clamp(1.1rem, 2.2vw, 1.8rem);
    --body-size: clamp(0.9rem, 1.8vw, 1.3rem);
    --small-size: clamp(0.8rem, 1.4vw, 1.1rem);
    --slide-padding: clamp(1.8rem, 5vw, 5rem);
    --content-gap: clamp(1rem, 2vw, 2rem);
    --element-gap: clamp(0.4rem, 1vw, 1rem);
}
* { margin: 0; padding: 0; box-sizing: border-box; }
html { scroll-snap-type: y mandatory; scroll-behavior: smooth; }
body { font-family: var(--font-main); background: var(--bg-dark); color: var(--text-light); }
.slide { width: 100vw; height: 100vh; overflow: hidden; scroll-snap-align: start; }
.slide-content { padding: var(--slide-padding); max-height: 100%; overflow: hidden; }
.section-slide .slide-content { display: flex; flex-direction: column; justify-content: center; align-items: flex-start; }
</style>
```

---

## 三、页面结构规范

### 章节标题页（section-slide）
每个章节必须有标题页，结构如下：
```html
<section class="slide section-slide">
    <div class="slide-content">
        <div class="section-number">01</div>
        <h2>章节标题</h2>
        <p class="section-desc">一句话描述核心价值</p>
        <!-- 全局章节导航（见第四章） -->
    </div>
</section>
```

### 内容页类型
| 类型 | 说明 | 适用场景 |
|------|------|---------|
| `split-slide` | 上下分割（深色标题+浅色内容）| 内容+表格组合 |
| 普通内容页 | 单色背景 | 多卡片/多表格页 |
| `section-slide` | 章节封面 | 每章入口 |

---

## 四、全局章节导航（每页必加）

在每个 section-slide 的 `.slide-content` 最后加入：

```html
<div class="chapter-indicator">
    <div class="ch-left">
        <div class="ch-num">01</div>
        <div class="ch-total">/ 09</div>
    </div>
    <div class="ch-divider"></div>
    <div class="ch-list">
        <div class="ch-item passed">01 数据获取</div>
        <div class="ch-item active">02 Excel数据处理</div>
        <div class="ch-item">03 市场分析</div>
        <div class="ch-item">04 市场平衡表制作</div>
        <div class="ch-item">05 市场信息聚合</div>
        <div class="ch-item">06 机构观点追踪</div>
        <div class="ch-item">07 交易策略分析</div>
        <div class="ch-item">08 实时数据监控</div>
        <div class="ch-item">09 报告制作</div>
    </div>
</div>
```

**CSS 样式（加到全局 `<style>` 中）：**
```css
.chapter-indicator {
    display: flex; align-items: flex-start;
    gap: clamp(0.5rem, 1vw, 0.9rem);
    margin-top: clamp(0.8rem, 1.5vw, 1.2rem);
}
.ch-left { display: flex; align-items: baseline; gap: clamp(0.3rem, 0.6vw, 0.5rem); flex-shrink: 0; }
.ch-num { font-size: clamp(1.8rem, 3.5vw, 3rem); font-weight: 800; color: var(--accent-blue); line-height: 1; }
.ch-total { font-size: clamp(0.9rem, 1.6vw, 1.3rem); color: rgba(255,255,255,0.3); line-height: 1; }
.ch-divider { width: 1px; height: clamp(1.4rem, 2.5vw, 2rem); background: rgba(255,255,255,0.12); flex-shrink: 0; margin-top: 0.1em; }
.ch-list { display: flex; flex-wrap: wrap; gap: clamp(0.25rem, 0.5vw, 0.45rem); align-content: flex-start; }
.ch-item {
    font-size: clamp(0.62rem, 1vw, 0.85rem);
    color: rgba(255,255,255,0.35);
    padding: clamp(0.15rem, 0.35vw, 0.3rem) clamp(0.4rem, 0.7vw, 0.6rem);
    border-radius: 4px; border: 1px solid rgba(255,255,255,0.08);
    white-space: nowrap;
}
.ch-item.active { color: #fff; background: rgba(67,97,238,0.25); border-color: rgba(67,97,238,0.6); font-weight: 700; box-shadow: 0 0 12px rgba(67,97,238,0.3); }
.ch-item.passed { color: rgba(67,97,238,0.7); border-color: rgba(67,97,238,0.2); }
```

---

## 五、卡片布局规范

### 2×2 卡片网格（四大渠道/四类数据）
```css
.grid-2x2 {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: clamp(0.5rem, 1vw, 0.8rem);
}
.card {
    background: var(--card-dark-bg);
    border-radius: 14px;
    padding: clamp(0.7rem, 1.2vw, 1rem);
    border: 1px solid var(--border-dark);
}
.card .card-title { font-size: clamp(0.95rem, 1.5vw, 1.25rem); font-weight: 700; }
.card .card-tag { display: inline-block; background: var(--accent-blue); color: #fff; font-size: clamp(0.6rem, 0.95vw, 0.78rem); padding: 0.1em 0.6em; border-radius: 20px; }
.card ul { list-style: none; padding: 0; }
.card li { font-size: clamp(0.68rem, 1.1vw, 0.9rem); color: var(--text-secondary); padding: 0.15rem 0; }
.card li::before { content: '·'; color: var(--accent-blue); margin-right: 0.4em; }
```

### 三列卡片（工具对比/方案对比）
```css
.grid-3col {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: clamp(0.5rem, 1vw, 0.8rem);
}
```

### 流程步骤卡片
```css
.method-steps {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: clamp(0.4rem, 0.8vw, 0.7rem);
}
.method-step {
    background: var(--card-dark-bg);
    border-radius: 12px; padding: clamp(0.55rem, 0.95vw, 0.8rem);
    border-left: 3px solid var(--accent-blue);
}
.method-step .ms-num { color: var(--accent-blue); font-weight: 800; font-size: clamp(0.68rem, 1.1vw, 0.9rem); }
.method-step .ms-title { font-size: clamp(0.82rem, 1.3vw, 1.1rem); font-weight: 700; margin: 0.2rem 0; }
.method-step .ms-desc { font-size: clamp(0.65rem, 1.05vw, 0.88rem); color: var(--text-secondary); line-height: 1.45; }
```

### 左右双栏布局
```css
.two-col {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: clamp(0.5rem, 1vw, 0.85rem);
}
```

---

## 六、每页溢出控制（Scoped CSS）

**重要原则**：每页内容不同，溢出问题不同。**不能**靠全局缩小字体解决，必须按页用 scoped CSS 单独控制。

### 模式
在每个 `<section>` 内加 `<style>`，用唯一 ID 限定：
```html
<section class="slide" id="unique-id">
    <style>
        #unique-id .slide-content { gap: clamp(0.4rem, 0.8vw, 0.7rem); }
        #unique-id table { font-size: clamp(0.6rem, 1vw, 0.85rem); }
        #unique-id table th { padding: clamp(0.25rem, 0.5vw, 0.4rem); }
        #unique-id table td { padding: clamp(0.18rem, 0.4vw, 0.32rem); }
        #unique-id .code-block { font-size: clamp(0.6rem, 1vw, 0.85rem); padding: clamp(0.4rem, 0.7vw, 0.6rem); }
        #unique-id h3 { font-size: clamp(0.82rem, 1.3vw, 1.1rem); }
        #unique-id .two-col { gap: clamp(0.4rem, 0.8vw, 0.7rem); }
    </style>
    <!-- 内容 -->
</section>
```

### 常见控制参数
| 元素 | 常用压缩参数 |
|------|------------|
| `.slide-content` gap | `clamp(0.4rem, 0.8vw, 0.7rem)` |
| `table` font-size | `clamp(0.6rem, 1vw, 0.85rem)` |
| `table td/th` padding | `clamp(0.18rem, 0.4vw, 0.32rem)` |
| `.code-block` font-size | `clamp(0.6rem, 1vw, 0.85rem)` |
| `.content-card` padding | `clamp(0.5rem, 0.9vw, 0.75rem)` |
| `.content-card li` | `clamp(0.65rem, 1.05vw, 0.88rem)` |

---

## 七、内容页设计模式

### 模式一：四大渠道页（2×2 卡片）
- 每张卡片：标题 + 标签（蓝色chip）+ 获取什么 + 要点列表
- 标签颜色：`background: var(--accent-blue); color: #fff;`

### 模式二：数据汇总方法论（六步流程）
- 上半部分：3×2 流程卡片（Step编号 + 标题 + 一句话描述）
- 下半部分：左右双栏（左侧操作要点 + 右侧典型场景示例）

### 模式三：真实文件展示页
- 说明文字行：图标 + 提示语
- 文件卡片：文件名 + 更新时间 + 路径 + 具体包含哪些数据

### 模式四：Claude Code 核心能力页（3×2 网格）
- 6张内容卡片，每卡：图标 + 标题 + 5个要点
- 每卡用 scoped CSS 控制字体大小防止溢出

---

## 八、避免的常见问题

| 问题 | 原因 | 解决方案 |
|------|------|---------|
| 内容溢出（滚动条出现） | 单页内容过多 | 减小 gap / font-size，用 scoped CSS |
| 表格单元格文字挤在一起 | padding 过大 | 单独设置 `td { padding: clamp(...) }` |
| 代码块溢出 | 多行格式字体过大 | `font-size: clamp(0.65rem, 1vw, 0.88rem)` 压缩为单行 |
| 卡片文字被截断 | 固定高度 | 不要设置固定高度，让内容自然撑开 |
| 深色背景上的深色文字 | 颜色选择失误 | 用 `--accent-blue-light` 或 `#a5d6ff` 作为文字颜色 |

---

## 九、输出文件规范

- **单文件**：所有 CSS/JS 内联到 HTML，不拆分
- **命名**：`[主题]-[风格].html`，如 `Claude_Code_Guide_ElectricStudio.html`
- **测试路径**：`.test/` 目录下
- **触发刷新**：`start "" "[绝对路径]"`（Windows）


