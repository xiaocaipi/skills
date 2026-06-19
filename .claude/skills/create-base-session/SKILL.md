---
name: create-base-session
description: 初始化项目，生成或更新项目级 CLAUDE.md 和 AGENTS.md。用户要求为某个服务、模块、代码库创建 Claude/Codex 项目引导文件、agent 使用说明、项目上下文文件，或明确说执行“功能一”时使用；执行前必须询问代码地址、项目地址、运行环境、服务名前缀。
---

# Create Base Session

## 功能一：生成 CLAUDE.md 和 AGENTS.md

只处理项目引导文件生成。不要生成 base session 理解文档；那是另一个功能。

## 执行前询问

如果用户没有一次性提供完整信息，先只询问下面四项：

1. 代码地址在哪里？
2. 项目地址在哪里？`CLAUDE.md` 和 `AGENTS.md` 生成到这个目录。
3. 运行环境是什么？例如 `ssh root@x.x.x.x`。如果用户不提供，跳过远端和 Kubernetes 查询。
4. 服务名前缀是什么？例如 `sms`。

不要提前询问 namespace。若用户提供了运行环境，由 agent 自己通过远端 `kubectl` 发现相关 namespace、Deployment、StatefulSet、DaemonSet、Service、ConfigMap 等信息。

## 需要在项目地址 做git 初始化
## 信息收集

基于代码地址只做轻量阅读，优先识别：

- 启动入口
- 主要配置文件
- 本地开发、构建、测试命令
- 和服务名前缀最相关的少量模块

如果提供了运行环境：

- 只执行只读命令。
- 使用服务名前缀发现基本环境信息：namespace、Workload 名称、Service 名称、主要 ConfigMap 名称。
- 只摘录必要线索，不展开完整环境变量、完整 ConfigMap、完整启动参数。
- 不要执行删除、重启、扩缩容、发布、写 ConfigMap 等会改变环境的命令。

可用命令示例，按用户给出的运行环境和服务名前缀替换：

```bash
ssh <运行环境> "kubectl get deploy,sts,ds,svc,cm -A | grep '<服务名前缀>'"
```

如果没有运行环境：

- 明确跳过远端运行时信息。
- 只根据代码生成文档。

## 文件生成

在项目地址下生成或更新：

- `CLAUDE.md`
- `AGENTS.md`

如果文件已存在，先读取原文件，保留仍然正确的项目约定，只更新与当前服务相关的上下文。不要删除用户手写的有效内容。

## CLAUDE.md 内容

用中文，极简，面向 Claude 使用。默认控制在 80 行以内，不写长篇架构分析。建议只包含：

- 项目定位
- 代码地址
- 项目地址
- 服务名前缀
- 关键入口：最多 3 条
- 主要命令：最多 5 条
- 环境信息：仅在用户提供运行环境并查询到结果时填写，只写 namespace、Workload、Service、ConfigMap 名称等少量线索
- 常用命令
- 注意事项

不要在 `CLAUDE.md` 里展开：

- 完整环境变量列表
- 完整 ConfigMap 内容
- 完整启动参数
- 大段代码流程说明
- 详细 Kubernetes YAML 摘要

## AGENTS.md 内容

用中文，简洁，面向 Codex/agent 使用。可以比 `CLAUDE.md` 稍详细，但仍保持短文档。建议包含：

- 工作边界
- 代码阅读入口
- 修改代码前的检查清单
- 测试和验证方式
- 远端环境使用规则：仅在用户提供运行环境时填写
- 禁止事项：不要执行破坏性命令，不要假设 namespace，不要把代码地址当项目地址

## 输出要求

- 中文输出。
- 内容短而可执行，`CLAUDE.md` 优先短。
- 明确区分代码地址和项目地址。
- 没有运行环境时，不要编造 Kubernetes、环境变量、ConfigMap 或启动参数。
- namespace 只能来自用户明确提供或实际查询结果。
