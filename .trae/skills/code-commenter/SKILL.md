---
name: "code-commenter"
description: "使用中文添加、优化或移除代码注释。当用户要求注释代码、添加文档、解释代码逻辑或清理注释时调用。"
---

# Code Commenter (代码注释器)

这个 skill 帮助管理各种编程语言的代码注释，使用中文提供详细的函数、类和关键逻辑步骤说明。

## 使用场景

在以下情况下调用此 skill：
- 用户要求为代码添加注释
- 用户想要解释或文档化现有代码
- 用户请求清理或优化现有注释
- 用户需要移除冗余或过时的注释
- 用户要求生成代码文档

## 注释风格

此 skill 遵循**详细风格**方法：
- 使用中文解释每个函数的用途、参数和返回值
- 文档化类属性和方法
- 澄清复杂逻辑和算法
- 为非显而易见的操作添加行内注释
- 使用标准文档格式（JSDoc、Docstring、Doxygen 等）

## 支持的语言

| 语言 | 注释风格 |
|------|----------|
| Python | Docstrings (`""" """`), `#` 行内注释 |
| JavaScript/TypeScript | JSDoc (`/** */`), `//` 行内注释 |
| Java | Javadoc (`/** */`), `//` 行内注释 |
| C/C++ | Doxygen (`/** */`), `//` 行内注释 |
| Go | Godoc (`//`), 标准注释 |
| Rust | 文档注释 (`///`, `//!`) |
| PHP | PHPDoc (`/** */`) |
| Ruby | RDoc (`=begin =end`), `#` 行内注释 |
| Shell/Bash | `#` 注释 |

## 注释指南

### 添加注释

1. **文件头**：添加文件用途的简要描述
2. **类/模块**：文档化整体用途和使用方法
3. **函数/方法**：包含：
   - 功能的简要描述
   - `@param` 每个参数的类型和描述
   - `@returns` 返回值的类型和描述
   - `@throws` 异常说明（如适用）
   - `@example` 使用示例（有帮助时）
4. **复杂逻辑**：添加行内注释解释决策背后的"原因"

### 优化注释

1. 移除只是重复代码的显而易见注释
2. 更新过时的注释以匹配当前代码
3. 合并冗余注释
4. 改进模糊注释的清晰度
5. 确保注释比阅读代码更有价值

### 移除注释

1. 删除被注释掉的代码（改用版本控制）
2. 移除显而易见/不言自明的注释
3. 清理已解决的 TODO/FIXME 项目
4. 移除误导性或错误的注释

## 示例

### Python 示例

**修改前：**
```python
def calculate_total(items, tax_rate):
    total = 0
    for item in items:
        total += item['price'] * item['quantity']
    return total * (1 + tax_rate)
```

**修改后：**
```python
def calculate_total(items: list[dict], tax_rate: float) -> float:
    """
    计算商品总价（含税）。

    遍历商品列表，累加每件商品的单价乘以数量，然后应用税率得到最终总价。

    Args:
        items: 字典列表，每个字典包含 'price'（单价，float）和
               'quantity'（数量，int）键，表示商品的单价和购买数量。
        tax_rate: 税率，以小数表示（例如 0.1 表示 10% 的税率）。

    Returns:
        含税总价，返回类型为 float。

    Example:
        >>> items = [{'price': 10.0, 'quantity': 2}, {'price': 5.0, 'quantity': 3}]
        >>> calculate_total(items, 0.1)
        38.5
    """
    total = 0
    for item in items:
        total += item['price'] * item['quantity']
    return total * (1 + tax_rate)
```

### TypeScript 示例

**修改前：**
```typescript
function fetchUser(id: number) {
  return fetch(`/api/users/${id}`)
    .then(res => res.json())
    .catch(err => console.error(err));
}
```

**修改后：**
```typescript
/**
 * 根据用户唯一标识符从 API 获取用户信息。
 *
 * 向用户端点发送 HTTP GET 请求，返回解析后的 JSON 响应。
 * 通过控制台日志处理网络错误。
 *
 * @param id - 要获取的用户的唯一标识符
 * @returns 返回一个 Promise，解析为用户对象，错误时返回 undefined
 *
 * @example
 * const user = await fetchUser(123);
 * console.log(user.name);
 */
function fetchUser(id: number): Promise<User | undefined> {
  return fetch(`/api/users/${id}`)
    .then(res => res.json())
    .catch(err => console.error(err));
}
```

### C++ 示例

**修改前：**
```cpp
typedef struct RPNLayerData {
    std::vector<int32_t> width;
    std::vector<int32_t> height;
    std::vector<float *> pred_data;
    std::vector<float *> cls_data;
} RPNLayerData;
```

**修改后：**
```cpp
/**
 * @struct RPNLayerData
 * @brief 区域建议网络（RPN）层数据结构。
 *
 * 存储来自 RPN 层的输出数据，包括空间维度（宽度和高度）以及
 * 预测和分类数据数组的指针。支持具有不同特征图大小的多个 RPN 层。
 *
 * RPN 层通过预测特征图中每个空间位置的对象边界和对象性分数
 * 来生成区域建议。
 */
typedef struct RPNLayerData {
    std::vector<int32_t> width;      /**< 每个 RPN 特征图的宽度维度 */
    std::vector<int32_t> height;     /**< 每个 RPN 特征图的高度维度 */
    std::vector<float *> pred_data;  /**< 边界框预测数据数组的指针 */
    std::vector<float *> cls_data;   /**< 分类/对象性分数数据数组的指针 */
} RPNLayerData;
```

## 最佳实践

1. **解释原因，而非内容**：注释应该解释推理过程，而不是重复代码
2. **保持更新**：代码变更时同步更新注释
3. **简洁明了**：详细不意味着冗长——要全面但高效
4. **使用标准格式**：遵循特定语言的文档约定
5. **文档化公共 API**：始终彻底文档化公共接口
6. **避免冗余**：不要为不言自明的代码添加注释
