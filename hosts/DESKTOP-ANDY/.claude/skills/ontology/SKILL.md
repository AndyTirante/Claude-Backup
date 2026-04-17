# ontology — 领域建模技能

This skill teaches **Stanford's 7-step ontology methodology** adapted for TypeScript + SQL domain modeling. It transforms unstructured domain knowledge into rigorous typed data architectures.

## Core Framework

The methodology is grounded in three theoretical pillars: Gruber's 1993 ontology definition, Noy & McGuinness's 7-step process, and Shen's 2025 enterprise applications. It emphasizes that there's no single correct way to model a domain—the best solution depends on the application—and that ontology development must be iterative with concepts close to real objects.

## The 7 Steps

1. **Determine Domain & Scope** — Write 5-10 competency questions that define boundaries
2. **Consider Reusing** — Check existing types, schemas, and open-source ontologies
3. **Enumerate Terms** — Brainstorm nouns, adjectives, verbs without organization
4. **Define Class Hierarchy** — Apply is-a litmus test; choose union vs extends vs composition
5. **Define Properties** — Distinguish intrinsic (owned) from extrinsic (relational) properties
6. **Define Constraints** — Align TypeScript compile-time, Zod runtime, and SQL storage layers
7. **Create Instances** — Validate types against real data; revise types, not data

## Decision Tools

The skill includes decision trees for choosing between discriminated unions, interface extension, or composition; determining enum vs string literal vs const objects; and classifying intrinsic vs extrinsic properties.

## Gruber's 5 Design Criteria

- **Clarity** — branded types over bare strings
- **Coherence** — exhaustive unions
- **Extendibility** — adding variants without modification
- **Minimal Encoding Bias** — meaningful values over magic numbers
- **Minimal Ontological Commitment** — only what's needed

## Auto-triggers

Keywords like "data model," "type hierarchy," "domain modeling," "competency questions," "ontology," and Chinese equivalents activate this skill automatically.

## 使用方法

技能会在遇到以下关键词时自动触发：
- "design a data model"
- "define types for"
- "build a taxonomy"
- "data model"
- "type hierarchy"
- "domain modeling"
- "competency questions"
- "ontology"

也可手动调用：

```
/ontology                          # 显示概述
/ontology analyze src/types/       # 审计现有类型系统
/ontology design "e-commerce"      # 设计新领域模型
/ontology refactor                 # 重构God Interface
```

## 核心价值

- **7步建模流程**：从Competency Questions到const数据验证，每步都有明确的TypeScript产出物
- **30+概念映射表**：本体论概念→TypeScript等价物的形式化翻译规则
- **Gruber 5准则**：评判数据模型质量的黄金标准
- **3层约束对齐**：TypeScript编译时 + Zod运行时 + SQL存储约束，三层一致

## 三步流程

该技能将斯坦福的7步Ontology 101方法论适配到TypeScript领域建模：

1. **确定域与范围** → 能力问题→验收标准
2. **枚举重要术语** → 名词→类，形容词→属性，动词→方法
3. **定义类与层次** → discriminated unions、继承关系
4. **定义属性** → 内在vs外在字段、ID引用
5. **定义约束** → TypeScript类型 + Zod模式 + SQL约束（三层）
6. **创建实例** → const数据数组、种子数据验证模型