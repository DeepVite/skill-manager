# skill-manager

> **Progressive-disclosure & multi-tier routing skill manager for AI coding agents** — keep agent skills scalable, accurate, and lightweight across tools.
> 基于**渐进式披露 + 多层路由 + 单一枢纽 + Skill Memory 分层**的 AI Agent Skill 全生命周期管理总纲。让 Agent 装得下上百个能力，同时保持极短初始上下文、更低 Token 消耗与多 harness 兼容。

---

## 为什么需要它：传统安装方式的 4 个 Bad Case

当你开始大量使用或安装 AI Agent Skill 时，传统的「直接全量平铺安装」会迅速撞上四个痛点：

1. **简单提问也背大包袱**：即使只是日常闲聊或问一个简单问题，会话启动仍会加载已安装的十几个甚至上百个 skill 描述。
2. **项目 / CLI 附带引发快速膨胀**：很多 CLI 或 MCP 工具在安装时会附带塞进一批 skill，动辄一次就是几十个，导致 skill 数量失控。
3. **触发冲突，命中率下降**：skill 一多，彼此描述语义重叠，容易产生命中矛盾，反而拉低真正需要时的触发准确率。
4. **每轮持续的上下文负担**：膨胀后的 skill 列表常驻上下文，每一轮对话都在白白消耗额外 Token。

---

## 核心优势

### 1. 渐进式披露 + 多层路由（按需加载）
- 发现层只保留极少数高内聚的路由入口，**普通对话、简单提问时不加载冗长上下文**。
- 只有当任务真正命中某个领域时，Agent 才顺着路由表按需 `Read` 具体子 skill 或规则文档（支持「注册路由 hub → 二级 hub → `references/` 规则文档」双层路由）。
- **相对官方渐进披露的增量价值**：各工具原生的渐进披露只省掉了 skill 正文，几十上百条 `description` 依然每轮常驻；本方案进一步把发现层本身也压扁到极少数路由入口。

### 2. 工具簇聚类：把 CLI / 项目附属的大批 Skill 收口到同一个路由下
- 针对安装即自带数十个 skill 的工具生态，按工具族统一收口到各自的单一路由 skill 下——例如 **钉钉 CLI、飞书 CLI、TAPD CLI、GitHub CLI、CNB CLI** 等。
- 源仓保留全部子 skill 文件（不丢能力），发现层每族只占 1 个入口（压扁初始上下文、消除跨工具触发打架）。

### 3. 统一管理多工具：单一枢纽跨 Harness 共享真身
- 所有 skill 源码只维护一份真身，通过目录链接（Windows `Junction` / macOS & Linux `Symlink`）统一挂到 `~/.agents/skills/`。
- Claude Code、Codex、Cursor、ZCode、Trae、Qoder 等多 harness 共享同一枢纽，改一处全生效，彻底告别多副本漂移。

### 4. Skill Memory 规则（`SKILL.md` 与 `skill-memory.md` 彻底分离）
- `SKILL.md` 只写可公开复用的通用规则；把 **「本机路径、路由表、个人偏好、skill + 项目的执行经验」** 等个性化内容沉淀进同目录 **`skill-memory.md`**（已纳入 `.gitignore`，永不随公开仓提交）。
- 团队/开源 skill 保持绝对干净；个人机器换机不丢经验、开源不泄隐私；且命名上避开 Windows 大小写不敏感下 `memory.md` 与 `MEMORY.md` / 第三方文档撞名的坑。

### 5. 收口多 Harness 官方 `skill-creator`，防抢触发并实现多工具兼容
- 在 `description` 显式声明「凡与 skill 相关的操作，优先读此 skill」，防止官方自带 `skill-creator` / `skill-installer` 抢触发、绕过源仓与二级路由纪律。
- 将 Claude Code / Codex / Cursor / ZCode / Antigravity 等多 harness 自带的官方 `skill-creator` 从顶层卸载/摘除后，统一收口到本 skill 路由下，按目标宿主按需 `Read` 调用（内置 [`references/multi-harness-routing.md`](references/multi-harness-routing.md) 探测信号与最小交集兼容速查表）。

---

## 最终收益与权衡（Trade-offs）

做好渐进式披露与路由治理后，最终能同时得到三件事：**Agent 能力上限更强、初始上下文更短、Token 消耗更少**。但落地时需要注意两个真实权衡：

1. **目录与路由划分不好，会导致 skill 命中不准**
   - **解法：按领域/工具族做合理分类聚类**。例如将钉钉 CLI 相关的全部子 skill 统一聚在同一个钉钉路由 skill 下，飞书 CLI、TAPD CLI、GitHub CLI、CNB CLI 同理；同类必聚、边界清晰，避免跨领域混装或拆分过细。
2. **渐进式披露会略微增加部分任务的运行时间**
   - 触发深层 skill 时会多一次按需读取文件的跳转。但这只是一次极轻的本地文件读取，增加的时间非常短，在实际使用中基本可以忽略不计，远小于每轮常驻庞大上下文的损耗。

---

## 术语速解（30 秒看懂）

| 词 | 大白话意思 |
|---|---|
| **Harness** | 你用的 AI 编程工具宿主，如 Claude Code、Codex、Cursor、ZCode、Antigravity 等 |
| **源仓 / 真身** | 你本地唯一存放 skill 源码的 Git 目录，改 skill 永远只改这里 |
| **统一枢纽** | `~/.agents/skills/` 这个公共总目录，用来把源仓真身统一挂给多款工具共用 |
| **路由 Hub / 二级资源** | 路由 Hub 是留在发现层的 1 个总入口；被它导航的几十个细分 skill 只留在源仓当二级资源，命中时才按路径读取 |

---

## 仓库结构

```text
skill-manager/
├── README.md                             # 仓库说明（痛点、核心优势、权衡、快速上手与联用指南）
├── LICENSE                               # Apache-2.0 开源协议
├── .gitignore                            # 屏蔽 skill-memory.md、本地项目记忆、草稿与系统临时文件
├── SKILL.md                              # 核心 skill 本体（六阶段生命周期、五条铁律、多层路由、多 harness 兼容）
├── references/
│   ├── skill-install.md                  # 二级安装手册（目录链接、安全卸载防误删、vendor 规范、巡检判读）
│   ├── multi-harness-routing.md          # 多 harness 探测信号、官方 skill-creator 典型路径与校验差异对照表
│   └── skill-memory-template.md          # 本机 skill-memory.md 四段式空白模板
└── scripts/
    └── Check-SkillLinks.ps1              # Windows 只读巡检脚本（查 junction / 实体副本 / 断链 / 两跳链接）
```

---

## 快速上手（4 步）

1. **克隆并链接到统一枢纽**
   - 把本仓库克隆到你的本地 skill 源码目录，再用目录链接挂到 `~/.agents/skills/skill-manager`（切勿复制副本；各 AI 工具 `skills/` 目录共享 `~/.agents/skills`，详见 [`references/skill-install.md`](references/skill-install.md)）：

   ```powershell
   # Windows (PowerShell)
   git clone https://github.com/DeepVite/skill-manager.git "$HOME\dev\my-skills\skill-manager"
   New-Item -ItemType Directory -Force "$HOME\.agents\skills" | Out-Null
   New-Item -ItemType Junction -Path "$HOME\.agents\skills\skill-manager" -Value "$HOME\dev\my-skills\skill-manager"
   ```

   ```bash
   # macOS / Linux
   git clone https://github.com/DeepVite/skill-manager.git ~/dev/my-skills/skill-manager
   mkdir -p ~/.agents/skills
   ln -s ~/dev/my-skills/skill-manager ~/.agents/skills/skill-manager
   ```

2. **初始化本机 `skill-memory.md`**
   - 将模板复制为与 `SKILL.md` 同级的 `skill-memory.md`（已在 `.gitignore` 中忽略），填入你的源码仓路径、已建二级路由表、个人偏好以及本机各 harness 官方 `skill-creator` 原件路径：

   ```bash
   cp references/skill-memory-template.md skill-memory.md
   ```

3. **收口各 Harness 官方 `skill-creator` 防抢触发**
   - 本 skill 的 `description` 已显式声明 **「凡与 skill 相关的操作，优先读此 skill」**。
   - 按 [`references/multi-harness-routing.md`](references/multi-harness-routing.md) 摘除/停用各 harness 自带官方 `skill-creator` 的顶层入口，保留原件并在 `skill-memory.md` 中登记，实现按宿主按需路由调用。
4. **日常交给 Agent 按生命周期执行 & 定期巡检**
   - 新建/引入 skill 时，Agent 会先过「二级路由前置门卫」核对分类表：命中既有分类直接收口入路由表，同域满 3 个主动询问是否建路由层。
   - 增删或迁移后，运行只读巡检核对断链：
     ```powershell
     # Windows (PowerShell)
     powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Check-SkillLinks.ps1 -Roots "$env:USERPROFILE\.agents\skills" -SourceRoots "$HOME\dev\my-skills"
     ```
     ```bash
     # macOS / Linux（列出失效软链，无输出即健康）
     find -L ~/.agents/skills -maxdepth 1 -type l
     ```

---

## 最小路由 Hub 范例（12 行）

以收口某 CLI 附带的十几个子 skill 为例——只把下面这 1 个路由 skill 链接进 `~/.agents/skills/`，其余子 skill 留在源码仓按路径按需 `Read`：

```markdown
---
name: dingtalk-tech-tools
description: 钉钉 CLI 操作总入口（群聊/文档/多维表/日程/待办/听记）。被导航的子 skill 不直接安装，按需读取。
---
# 钉钉 CLI 路由
| 意图 | 命令前缀 | 深读源码真身路径 |
|---|---|---|
| 读写多维表 | `dws aitable` | `<源仓>/vendor/dingtalk-aitable/SKILL.md` |
| 查日程/约会 | `dws calendar` | `<源仓>/vendor/dingtalk-calendar/SKILL.md` |
| 查群聊/发消息 | `dws chat` | `<源仓>/vendor/dingtalk-chat/SKILL.md` |
- 维护红线：新增能力只改本表，永不将子 skill 装回 `~/.agents/skills/`；本机账号与踩坑写进同目录 `skill-memory.md`。
```

---

## 配套使用：Skill Memory 与 Project Memory（`DeepVite/memory-manager`）

本仓库与已开源的姊妹仓 [`DeepVite/memory-manager`](https://github.com/DeepVite/memory-manager) 是一对互补搭档，共同构成 Agent 的**技能与记忆双层体系**：

### 1. Skill Memory（内置于本仓库）

- 每个 skill 目录遵循「**通用规则放 `SKILL.md`，个性化内容放 `skill-memory.md`**」的分层约定（详见 [`references/skill-install.md`](references/skill-install.md) §一）。
- 本机路径、二级路由分类表、官方 `skill-creator` 登记表、个人偏好、**skill × 项目执行经验**全部沉淀在同目录 `skill-memory.md`；Agent 使用该 skill 时「存在即读、发现即更」，`.gitignore` 默认将其忽略，保证团队/开源 skill 彻底干净、换机不丢经验。

### 2. 与 Project Memory 的分工边界

| 维度 | Project Memory（[`DeepVite/memory-manager`](https://github.com/DeepVite/memory-manager)） | Skill Memory（本仓库 `skill-manager`） |
|---|---|---|
| **记什么** | 跨 skill 通用的项目架构选型、业务口径、历史结论、全局偏好 | 单个 skill 的本机路径、路由表、个人偏好、**skill × 项目执行经验**、vendor 版本 |
| **落盘位置** | `<项目根>/project-memory/`（`MEMORY.md` + 主题文件） | `<skill 目录>/skill-memory.md`（与 `SKILL.md` 同级） |
| **是否进 Git** | 通常随项目仓库提交，支持团队共享 | **严禁进公共仓**（`.gitignore` 自动忽略，仅留本机） |
| **读取时机** | 每会话按 `AGENTS.md` 规则读索引、按需读正文 | 仅在调用或维护该 skill 时自动读取，不污染无关对话 |

### 3. 组合使用（3 步闭环）

1. **用 `skill-manager` 安装 `memory-manager`**：将 [`DeepVite/memory-manager`](https://github.com/DeepVite/memory-manager) 克隆进你的本地 skill 源仓，并链接到 `~/.agents/skills/memory-manager`，让 Claude Code / Codex / Cursor / ZCode 等工具共享同一套记忆管理器。
2. **两层记忆各司其职**：项目级通用决策交给 `memory-manager` 落盘 `project-memory/`；单个 skill 的本机路径、个人偏好与项目执行经验交给 `skill-manager` 落盘 `<skill>/skill-memory.md`，互不串味。
3. **防误提交兜底**：本仓库 `.gitignore` 已同时屏蔽 `skill-memory.md`（含旧名 `memory.md`）与 `project-memory/`，即使在维护开源 skill 仓时开启了 `memory-manager`，也不会把本机记忆误提交到 GitHub。

---

## License

[Apache-2.0](LICENSE)
