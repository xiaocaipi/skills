---
name: "code-flow-analyzer"
description: "通过递归追踪所有函数调用，深入分析代码执行流程。当用户想要理解代码逻辑、追踪执行路径、完整分析函数调用链，或生成 Mermaid 流程图时调用。"
---
# 很重要执行前需要询问用户文档保存的路径
# Code Flow Analyzer (代码流程分析器)
#要使用codegraph分析代码

这个 skill 帮助深度分析代码的执行流程，通过递归追踪所有函数调用的内部实现，生成完整的调用链、**Mermaid 可视化流程图**、详细逻辑描述以及输入输出分析。使用中文输出所有分析结果，并将最终结果保存到 Markdown 文档中。

## 使用场景

在以下情况下调用此 skill：
- 用户要求分析代码的执行流程
- 用户想要理解某段代码的逻辑
- 用户请求生成流程图或时序图
- 用户需要分析函数之间的调用关系
- 用户想要了解代码的依赖关系
- 用户请求解释代码的运行步骤
- 用户需要了解函数的输入输出参数
- 用户希望深入分析方法内部实现
- **用户要求生成 Mermaid 图表**

## 核心特性

### 1. 递归深度分析
- 不仅分析表面代码，而是追踪所有调用的方法
- 查找并分析方法在项目中其他文件的实现
- 构建完整的调用树（Call Tree）
- 展示每个方法的内部逻辑

### 2. 完整调用链
- 从入口点开始，展开所有层级的调用
- 区分标准库、第三方库和项目内部方法
- 标识递归调用和循环依赖
- 展示调用深度和广度

### 3. 多维度分析
- **执行流程**: 代码执行的顺序和路径
- **数据流**: 数据的传递、转换和存储
- **控制流**: 条件判断、循环、异常处理

### 4. Mermaid 可视化图表
- **系统架构图**: 展示组件层次关系
- **生命周期流程图**: 展示创建/处理/销毁流程
- **时序图**: 展示方法调用时序
- **决策流程图**: 展示条件判断逻辑
- **数据流图**: 展示数据转换过程

## 执行步骤

当用户请求代码流程分析时，按照以下步骤执行：

### 步骤 1: 理解需求
- 确认要分析的代码文件路径
- 确认是否需要保存到指定目录
- 确认分析深度要求
- 确认是否需要特定类型的流程图

### 步骤 2: 读取入口文件
- 使用 Read 工具读取目标文件
- 识别入口函数（如 main()）
- 列出所有直接调用的方法

### 步骤 3: 递归查找方法实现
对于入口函数中调用的每个方法：
- **标准库方法**: 简要说明功能，不深入实现
- **第三方库方法**: 简要说明功能，不深入实现
- **项目内部方法**: 
  - 使用 Glob/SearchCodebase 查找方法定义
  - 使用 Read 读取方法实现
  - 分析方法内部的调用链
  - 递归重复此过程

### 步骤 4: 构建完整调用树
```
main()
├── 标准库方法() - 简要说明
├── 第三方方法() - 简要说明
└── 项目内部方法1() - 详细分析
    ├── 内部方法1-1() - 详细分析
    │   └── 内部方法1-1-1() - 详细分析
    └── 内部方法1-2() - 详细分析
        ├── 内部方法1-2-1()
        └── 内部方法1-2-2()
```

### 步骤 5: 分析每个方法的细节
对于每个项目内部方法，分析：
- **输入参数**: 类型、含义、是否可选
- **返回值**: 类型、含义、错误处理
- **内部逻辑**: 执行步骤、条件分支、循环
- **调用关系**: 调用了哪些其他方法
- **异常处理**: 错误场景和处理方式
- **性能考虑**: 是否有并发、批处理等优化

### 步骤 6: 生成 Mermaid 可视化图表
根据代码特点生成以下图表（**必须包含**）：

#### 6.1 系统架构图 (flowchart TB)
展示组件层次关系：
```mermaid
flowchart TB
    subgraph Client["客户端层"]
        C1["客户端1"]
        C2["客户端2"]
    end
    subgraph Service["服务层"]
        S1["Service A"]
        S2["Service B"]
    end
    C1 --> S1
    C2 --> S2
```

#### 6.2 生命周期流程图 (flowchart LR/TD)
展示创建/处理/销毁流程：
```mermaid
flowchart LR
    A[创建] --> B[处理]
    B --> C[销毁]
```

#### 6.3 时序图 (sequenceDiagram)
展示方法调用时序，包含输入输出信息。建议采用**总体时序图 + 子时序图**的方式组织：

##### 6.3.1 总体时序图
展示完整的端到端数据流转过程，包含所有关键组件和数据流向：
```mermaid
sequenceDiagram
    participant App as 应用系统
    participant Kafka as Kafka集群
    participant Service as 数据处理服务
    participant DB as 数据库集群
    participant Storage as 存储系统
    
    Note over App,Storage: 完整数据流转总览
    
    App->>Kafka: 1. 发送消息
    Note over Kafka: Topic: user_events<br/>Topic: order_events<br/>Topic: log_events
    
    Kafka->>Service: 2. 消费消息
    Note over Service: 数据处理服务<br/>包含多个处理模块
    
    Service->>DB: 3. 写入业务数据
    Note over DB: 表: user_table<br/>表: order_table<br/>表: log_table
    
    Service->>Storage: 4. 存储原始数据
    Note over Storage: HDFS: /data/raw/<br/>本地: /tmp/cache/
    
    DB-->>Service: 5. 确认写入
    Storage-->>Service: 6. 确认存储
    Service-->>Kafka: 7. 提交offset
```

##### 6.3.2 子时序图拆分
将总体时序图中的关键步骤拆分为详细的子时序图：

**子时序图1: Kafka消息生产**
```mermaid
sequenceDiagram
    participant Producer as Kafka生产者
    participant Topic as Topic: user_events
    participant Partition as 分区选择器
    
    Producer->>Partition: 选择分区
    Note over Partition: 分区策略: key hash<br/>分区数: 3
    Partition->>Topic: 发送到指定分区
    Note over Topic: Topic名称: user_events<br/>分区0: user_events-0<br/>分区1: user_events-1<br/>分区2: user_events-2
    Topic-->>Producer: 返回offset
```

**子时序图2: 数据消费与处理**
```mermaid
sequenceDiagram
    participant Consumer as 数据消费者
    participant Topic as Topic: user_events
    participant Parser as 数据解析器
    participant Validator as 数据校验器
    
    Topic->>Consumer: 拉取消息批次
    Note over Consumer: 批次大小: 100条<br/>超时时间: 5s
    Consumer->>Parser: 解析JSON
    Note over Parser: 输入格式: JSON<br/>输出格式: Struct
    Parser->>Validator: 校验数据
    Note over Validator: 校验规则: schema<br/>必填字段: user_id, event_type
    Validator-->>Consumer: 返回处理结果
```

**子时序图3: 数据库写入**
```mermaid
sequenceDiagram
    participant Service as 数据处理服务
    participant Table as 数据表: user_table
    participant Index as 索引管理器
    
    Service->>Table: 批量插入数据
    Note over Table: 表名: user_table<br/>数据库: analytics_db<br/>字段: user_id, name, email
    Table->>Index: 更新索引
    Note over Index: 索引字段: user_id<br/>索引类型: B-Tree
    Index-->>Table: 索引更新完成
    Table-->>Service: 返回插入结果
```

**子时序图4: 存储系统写入**
```mermaid
sequenceDiagram
    participant Service as 数据处理服务
    participant HDFS as HDFS路径: /data/user/
    participant Local as 本地路径: /tmp/cache/
    
    Service->>HDFS: 写入原始数据
    Note over HDFS: HDFS路径: /data/user/events/<br/>文件格式: Parquet<br/>压缩方式: Snappy
    HDFS-->>Service: 确认写入
    
    Service->>Local: 缓存临时数据
    Note over Local: 本地路径: /tmp/cache/user/<br/>缓存策略: LRU<br/>过期时间: 24h
    Local-->>Service: 确认缓存
```

#### 6.4 决策流程图 (flowchart TD)
展示条件判断逻辑：
```mermaid
flowchart TD
    A{条件判断} -->|Yes| B[执行A]
    A -->|No| C[执行B]
```

#### 6.5 数据流图 (flowchart LR)
展示数据转换过程：
```mermaid
flowchart LR
    Input["输入"] --> Process["处理"] --> Output["输出"]
```

### 步骤 7: 整理分析内容
按照以下结构整理：
1. 文件信息和概述
2. **系统架构流程图** (Mermaid)
3. 完整调用树（深度展开）
4. 每个核心方法的详细分析
5. 数据流分析
6. 关键决策点和条件分支
7. 异常处理分析
8. 总结

### 步骤 8: 生成文档
- 使用 Write 工具保存到 Markdown 文件
- 文件名格式: `code_flow_analysis_{function_name}_deep.md`
- 保存到用户指定目录或当前工作目录

## Mermaid 图表生成规范

### 图表类型选择指南

| 场景 | 推荐图表类型 | 语法 |
|------|-------------|------|
| 组件层次关系 | 系统架构图 | `flowchart TB` |
| 生命周期 | 流程图 | `flowchart LR` |
| 方法调用顺序 | 时序图 | `sequenceDiagram` |
| 条件判断逻辑 | 决策流程图 | `flowchart TD` |
| 数据转换过程 | 数据流图 | `flowchart LR` |
| 状态转换 | 状态图 | `stateDiagram-v2` |
| 类关系 | 类图 | `classDiagram` |

### 图表设计原则

1. **层次清晰**: 使用 subgraph 分组相关组件
2. **颜色标注**: 对关键节点使用 style 标注
3. **箭头标注**: 使用 `"|描述|"` 标注流程含义
4. **避免交叉**: 合理布局减少线条交叉
5. **保持一致**: 相同类型的组件使用相同的样式

### 常用 Mermaid 语法

```mermaid
%% 流程图
flowchart TD
    A[开始] --> B{判断}
    B -->|Condition1| C[处理1]
    B -->|Condition2| D[处理2]
    C --> E[结束]
    D --> E
    
    %% 样式标注
    style A fill:#f9f,stroke:#333
    style E fill:#bfb,stroke:#333

%% 时序图 - 总体时序图示例
sequenceDiagram
    participant App as 应用系统
    participant Kafka as Kafka集群
    participant Service as 数据处理服务
    participant DB as 数据库集群
    participant Storage as 存储系统
    
    Note over App,Storage: 完整数据流转总览
    
    App->>Kafka: 1. 发送消息
    Note over Kafka: Topic: user_events<br/>Topic: order_events
    Kafka->>Service: 2. 消费消息
    Service->>DB: 3. 写入业务数据
    Note over DB: 表: user_table<br/>数据库: analytics_db
    Service->>Storage: 4. 存储原始数据
    Note over Storage: HDFS: /data/raw/<br/>本地: /tmp/cache/
    DB-->>Service: 5. 确认写入
    Storage-->>Service: 6. 确认存储
    Service-->>Kafka: 7. 提交offset

%% 子图分组
flowchart TB
    subgraph Group1["组1"]
        A1["节点1"]
        A2["节点2"]
    end
    subgraph Group2["组2"]
        B1["节点3"]
    end
    A1 --> B1
```

## 分析方法详解

### 如何查找方法实现

#### Go 语言
```bash
# 查找函数定义
grep -r "func FunctionName" --include="*.go" .

# 查找方法定义
grep -r "func (.*) MethodName" --include="*.go" .
```

#### Python 语言
```bash
# 查找函数定义
grep -r "def function_name" --include="*.py" .

# 查找类方法
grep -r "class ClassName" --include="*.py" .
```

#### Java 语言
```bash
# 查找方法定义
grep -r "public.*methodName" --include="*.java" .
```

#### C++ 语言
```bash
# 查找函数定义
grep -r "return_type FunctionName" --include="*.cpp" --include="*.hpp" --include="*.h" .

# 查找类方法
grep -r "class ClassName" --include="*.hpp" --include="*.h" .
```

### 分析方法调用的优先级

1. **必须深入分析**: 项目内部定义的方法
2. **简要说明**: 项目内部库、公共工具类
3. **仅列出名称**: 标准库、第三方库

### 递归终止条件

- 到达标准库方法
- 到达第三方库方法
- 方法实现非常简单（< 5行）
- 检测到循环依赖
- 递归深度超过合理范围（如10层）

## 输出模板

### 完整深度分析模板

```markdown
# 代码流程深度分析报告

## 文件信息
- **文件路径**: [文件路径]
- **分析时间**: [时间]
- **语言**: [编程语言]
- **分析深度**: 递归深度分析

## 概述
[代码整体功能描述]

## 系统架构流程图

### 1. 整体架构图
```mermaid
flowchart TB
    subgraph Client["客户端层"]
        C1["客户端1"]
    end
    subgraph Service["服务层"]
        S1["Service"]
    end
    C1 --> S1
```

### 2. 生命周期流程图
```mermaid
flowchart LR
    A[创建] --> B[处理] --> C[销毁]
```

### 3. 时序图

#### 3.1 总体时序图
```mermaid
sequenceDiagram
    participant App as 应用系统
    participant Kafka as Kafka集群
    participant Service as 数据处理服务
    participant DB as 数据库集群
    participant Storage as 存储系统
    
    Note over App,Storage: 完整数据流转总览
    
    App->>Kafka: 1. 发送消息
    Note over Kafka: Topic: user_events<br/>Topic: order_events
    Kafka->>Service: 2. 消费消息
    Service->>DB: 3. 写入业务数据
    Note over DB: 表: user_table<br/>数据库: analytics_db
    Service->>Storage: 4. 存储原始数据
    Note over Storage: HDFS: /data/raw/<br/>本地: /tmp/cache/
    DB-->>Service: 5. 确认写入
    Storage-->>Service: 6. 确认存储
    Service-->>Kafka: 7. 提交offset
```

#### 3.2 子时序图 - 数据消费处理
```mermaid
sequenceDiagram
    participant Consumer as 数据消费者
    participant Topic as Topic: user_events
    participant Parser as 数据解析器
    participant Validator as 数据校验器
    
    Topic->>Consumer: 拉取消息批次
    Note over Consumer: 批次大小: 100条<br/>超时时间: 5s
    Consumer->>Parser: 解析JSON
    Note over Parser: 输入格式: JSON<br/>输出格式: Struct
    Parser->>Validator: 校验数据
    Note over Validator: 校验规则: schema<br/>必填字段: user_id, event_type
    Validator-->>Consumer: 返回处理结果
```

## 完整调用树

```
[完整的调用层次树]
```

## 核心方法详细分析

### 1. [方法名1]
**位置**: [文件路径]:[行号]

**输入输出**:
| 参数 | 类型 | 方向 | 描述 |
|------|------|------|------|
| param1 | type | 输入 | 描述 |
| return | type | 返回 | 描述 |

**内部实现**:
```
[详细描述内部逻辑]
```

**调用关系**:
- 调用: [方法A], [方法B], [方法C]
- 被调用: [方法X], [方法Y]

---

### 2. [方法名2]
[同样的详细分析...]

## 数据流分析
[数据的流转过程 + Mermaid 数据流图]

## 关键决策点
| 位置 | 条件 | 结果 | 说明 |
|------|------|------|------|
| 行号 | 条件 | 结果 | 说明 |

## 异常处理
[异常场景和处理方式]

## 总结
[整体总结]
```

## 示例

### 示例: 分析 main.go

**输入**: 用户要求分析 `/path/to/main.go`

**执行过程**:
1. 读取 main.go，发现 main() 函数
2. main() 调用了:
   - flag.Parse() → 标准库，简要说明
   - initLog() → 项目内部，深入分析
   - utils.LoadConfig() → 项目内部，深入分析
   - service.NewService() → 项目内部，深入分析
   - service.Run() → 项目内部，深入分析

3. 查找并分析 initLog():
   - 在 main.go 中找到实现
   - 内部调用 log.ParseLevel(), log.SetLevel() → 第三方库，简要说明

4. 查找并分析 utils.LoadConfig():
   - 使用 Glob 找到 pkg/utils/config.go
   - 读取实现，发现调用 ioutil.ReadFile(), json.Unmarshal()
   - 标准库方法，简要说明

5. 查找并分析 service.NewService():
   - 使用 Glob 找到 internal/service/service.go
   - 读取实现，发现内部调用多个方法
   - 递归分析每个方法...

6. 构建完整调用树

7. **生成 Mermaid 图表**:
   - 系统架构图
   - 生命周期流程图
   - 时序图
   - 数据流图

8. 生成深度分析报告

## 最佳实践

1. **优先分析项目内部代码**: 标准库和第三方库只需简要说明
2. **控制递归深度**: 避免过深的递归导致分析过于庞大
3. **关注核心逻辑**: 重点分析方法的核心业务逻辑
4. **标注方法来源**: 清晰标注每个方法来自哪个文件
5. **使用 Mermaid 图表**: 复杂调用关系必须使用 Mermaid 图表展示
6. **图表类型多样化**: 根据场景选择合适的图表类型
7. **保持结构一致**: 每个方法使用相同的分析结构
8. **及时保存结果**: 分析完成后立即写入文件

## 注意事项

- 递归分析可能会产生大量内容，注意控制报告大小
- 对于大型项目，可能需要限制分析深度
- 注意处理循环依赖的情况
- 标准库和第三方库不需要深入实现细节
- 重点关注项目内部的业务逻辑
- **Mermaid 图表必须包含**: 每个分析报告至少包含系统架构图、时序图、数据流图等核心图表

### Mermaid 语法兼容性注意事项

在使用 Mermaid 10.7.0 或类似版本时，注意以下语法限制：

1. **节点 ID 使用英文字母和数字**：避免使用中文作为节点 ID
   ```mermaid
   %% 正确
   A[开始] --> B[处理]
   
   %% 避免
   开始 --> 处理
   ```

2. **箭头标签避免中文引号**：使用英文引号或不使用引号
   ```mermaid
   %% 正确
   A -->|Yes| B
   A -->|No| B
   A -- 标签 --> B
   
   %% 避免（可能导致 Syntax error）
   A -->|"是"| B
   A -->|"否"| B
   ```

3. **菱形节点 {} 内禁止使用问号 ?**：这是最常见的 Syntax error 原因
   ```mermaid
   %% 正确
   A{条件判断}
   B{检查version}
   C{是否匹配}
   
   %% 避免（导致 Syntax error in text）
   A{条件判断?}
   B{version?}
   C{args[0] === '--version'?}
   ```

4. **菱形节点 {} 内禁止使用连字符 -**：连字符会被解析为运算符
   ```mermaid
   %% 正确
   A{检查daemon}
   B{检查chrome}
   
   %% 避免
   A{daemon-worker?}
   B{chrome-mcp?}
   ```

5. **菱形节点 {} 内禁止比较运算符**：`===`, `==`, `!==` 等会导致解析错误
   ```mermaid
   %% 正确
   A{检查长度}
   B{比较参数}
   
   %% 避免
   A{args.length === 1}
   B{args[0] === '--version'}
   ```

6. **菱形节点 {} 内禁止方括号和花括号**：`[]`, `()` 在菱形节点内会干扰解析
   ```mermaid
   %% 正确
   A{检查数组}
   B{调用函数}
   
   %% 避免
   A{args[2]}
   B{func(args)}
   ```

7. **避免特殊字符**：节点文本中避免使用 `[]`, `()`, `->`, `?` 等特殊字符
   ```mermaid
   %% 正确
   A[handleMap插入数据]
   B[wrapper赋值handle]
   C[return或exit]
   
   %% 避免
   A[handleMap[key] = wrapper]
   B[wrapper->handle = newHandle]
   C[return/process.exit]
   ```

8. **圆角矩形语法**：`([...])` 语法可能不被支持，使用普通方括号 `[...]`
   ```mermaid
   %% 可能不兼容
   A([圆角矩形])
   
   %% 更兼容
   A[普通矩形]
   ```

9. **subgraph 语法兼容性**：部分 Mermaid 版本对 subgraph 支持不完整
   ```mermaid
   %% 可能不兼容复杂 subgraph
   flowchart TB
       subgraph Group["组名"]
           A["节点"]
       end
   
   %% 更兼容：简化或避免使用 subgraph
   flowchart TB
       A[节点1] --> B[节点2]
   ```

10. **节点定义和边连接必须分开**：不能在同一条边上定义新节点
    ```mermaid
    %% 错误：在边上定义节点
    RewriteArgv --> CheckBare{bare?}
    
    %% 正确：先定义节点，再连接
    CheckBare{bare}
    RewriteArgv --> CheckBare
    ```

11. **菱形节点内使用纯中文或纯英文**：避免中英文混合特殊字符
    ```mermaid
    %% 正确
    A{检查version}
    B{需要异步加载}
    C{handled}
    
    %% 避免
    A{检查 --version}
    B{需要异步加载?}
    C{result.handled?}
    ```

12. **优先使用简单语法**：
    - 使用 `-- 标签 -->` 替代 `-->`
    - 使用标准节点形状：矩形 `[]`，菱形 `{}`，圆形 `()`
    - 避免嵌套过深的 subgraph
    - 菱形节点内保持简洁，仅使用"动词+名词"格式

## 输出要求

- 所有分析结果必须保存到 Markdown 文档
- 文档必须包含完整的调用树（深度展开）
- 必须详细分析每个项目内部方法的实现
- **必须包含 Mermaid 可视化图表**（系统架构图、时序图、数据流图等核心图表）
- 文件名应清晰反映分析内容和深度
- 必须告知用户文档的保存路径
