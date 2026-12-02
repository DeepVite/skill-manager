---
name: skill-manager
description: 凡与 skill 相关的操作，优先读此 skill（优先于各 harness 官方 skill-creator / skill-installer）。AI coding agent skill 全生命周期管理总纲：创建、安装、升级、停用、渐进式披露与多层路由、CLI 工具簇收口、Skill Memory 分层（skill-memory.md）及多 harness 官方 skill-creator 统一收口路由。当要新建/修改/停用/整理 skill，或治理 skill 膨胀、上下文过长与命中率下降时使用。
license: Apache-2.0
metadata:
  version: "0.1.0"
---

# Skill Manager · AI Agent Skill 全生命周期管理总纲

> 用**渐进式披露 + 多层路由 + 工具簇聚类 + 单一枢纽 + Skill Memory 分层 + 多 Harness `skill-creator` 统一收口**，解决 skill 越装越多导致的上下文膨胀、触发冲突、多工具漂移与隐私混写问题。

## 0. 职责范围（六个阶段）

| 阶段 | 本 skill 管什么 | 具体动作在哪节 |
|---|---|---|
| 创建 | 路由前置检查、落点决策、命名、frontmatter 与多 harness 兼容 | §4.1、§4.8 |
| 安装 | 安装方式决策；机械操作路由到 `references/skill-install.md` | §4.2 |
| 升级迭代 | 自建改动回灌、项目副本同步、vendor 上游更新、过期检测 | §4.3 |
| 版本管理 | `version` 字段 + 自建 `CHANGELOG.md` 规范 | §4.4 |
| 状态切换 | 启用/停用的正确操作与实测坑 | §4.5 |
| 路由与记忆 | 渐进式披露、工具簇聚类、Skill Memory 边界、官方 `skill-creator` 收口 | §4.6、§4.7、§4.8 |

不管：不动 vendor 第三方副本内容（禁手改）；单 harness 专有校验/评估细则按需路由至对应官方 `skill-creator` 原件（§4.8）。

## 1. 推荐拓扑（单一枢纽 + 多工具共用）

```text
~/.agents/skills/                          ← 唯一枢纽（顶层一层被宿主扫描）
  ├─ <skill>/                              真身或目录链接（Windows Junction / POSIX Symlink）
  └─ .system/                              系统内置 skill（点开头目录的发现例外）

原生自动读 ~/.agents/skills 的宿主          ← 无需额外挂载（Claude Code / Codex / Cursor / ZCode 等按实测）
不自动读 ~/.agents/skills 的宿主            ← 支持两跳：在宿主专属目录挂链接指向 ~/.agents/skills
  └─ 例如 Antigravity：不支持自动全量读用户级 ~/.agents/skills，需在 ~/.gemini/ 下做两跳挂载（或配 skills.json）

<repo>/.agents/skills/                     ← 项目级（单项目专用）
<your-skills-repo>/                        ← 统一源码仓库（唯一真身，版本控制在这里）
```

- **安装前自检 `.agents` 支持度**：模型在建链前，**直接查看自己当前对话上下文里已加载的 skill 路径**——若上下文中已出现 `~/.agents/skills/...`，说明当前 harness 会自动读取 `.agents`，只需挂到 `~/.agents/skills/` 即可；若没有（如 Antigravity 仅认 `~/.gemini/`），则在宿主专属目录（如 `~/.gemini/`）做两跳链接指向 `~/.agents/skills/`（详见 `references/skill-install.md` §三）。
- **发现顺序（前优先）**：显式配置根 → 用户级枢纽 → 工作区项目级 → 插件根。同名只加载最先发现的；**用户级优先于项目级**。
- **二级资源**：源仓里保留文件、但不进发现层的 skill 或手册（如本仓 `references/skill-install.md`、`references/multi-harness-routing.md`）。由本 skill 或路由 hub 按路径 `Read` 按需调度。

## 2. 五条铁律（实测沉淀）

1. **优先读此 skill；必要时卸载官方 skill 并纳入本 skill 路由**：凡涉及 skill 的创建、安装、修改、停用或治理，必须优先触发并读取本 skill（先过二级路由门卫、定落点、走源仓）。若各 harness 自带的官方 skill（如 Claude Code / Codex / Cursor / ZCode 官方 `skill-creator`、`skill-installer` 或 CLI 自带的大批官方 skill）留在顶层发现层会抢占触发、绕过本 skill 规范或撑爆上下文，**必要时应卸载/摘除其顶层发现入口，保留原件并收口纳入本 skill（或对应域 hub）的路由中，按当前宿主按需 `Read` 调用**（§4.8）。
2. **落点按「谁用」定**：跨项目高频独立域 → 枢纽链接；同域工具簇/长尾 → 二级资源收口进路由 hub；单项目专用 → 项目 `.agents/skills` 实体副本；一次性/有官方插件版 → 不装。
3. **「全局关、项目内开」= 禁用户级 + 项目实体副本**。宿主通常按解析后的真实路径匹配禁用规则，项目里放链接会被连坐。
4. **配置层 `enable:false` 对顶层链接态副本可能不生效**。要真正减载释放上下文，首选摘除链接（含逐项镜像目录），必要时补系统兜底键。
5. **公共规则与私有记忆彻底分离（Skill Memory 规则）**：每个 skill 坚持「`SKILL.md`（标准化通用规则，可团队共享/开源）+ `skill-memory.md`（本机路径、路由表、个人偏好、skill×项目执行经验，`.gitignore` 忽略，永不进公共仓）+ 安装点」三件套；自建可另配 `CHANGELOG.md`（§4.4）。

## 3. 生命周期决策树（拿到任何 skill 请求先走这个）

```text
要做什么？
├─ 全新创建 → §4.1 查二级路由分类表定落点 → §4.8 按目标 harness 路由官方 skill-creator → §4.2 安装 → §4.4 版本记录
├─ 改现有 skill → 改源仓真身（私有经验写进 skill-memory.md）→ §4.3 同步项目副本 → §4.4 bump version
├─ 不再需要 → §4.5 停用（摘链接优先于 enable:false）
├─ 又要用停用的 → §4.5 启用（重建链接或删禁用键）
└─ 同域/同工具簇堆了 ≥3 个 → §4.6 主动问用户要不要做路由层收口
```

## 4. 六阶段操作规范

### 4.1 创建

1. **命名**：`name` = 目录名，使用 `kebab-case`（仅小写字母、数字、连字符；禁空格与大写）。
2. **二级路由前置门卫（定落点前必过，防盲目直挂全局）**：
   - 先读同目录 **`skill-memory.md` 的「已建二级路由分类表」**（首次使用按 `references/skill-memory-template.md` 初始化），并核对源仓同域存量（个人具体的路由分类清单只维护在 `skill-memory.md`，不硬编码进本文件）：
     - **命中已有二级路由分类** → **默认不建全局顶层链接、不单独加全局白名单**；源码作为二级资源放入源仓，直接在对应路由 hub 的路由表中补一行指向源仓真身（仅当用户明确点名该 skill 极高频需一级直挂时例外）。
     - **未命中已有路由，但本次新建后同域达到 ≥3 个 skill** → **在安装落盘前立即触发 §4.6 问询**（问用户是顺手建二级路由收口，还是直接挂全局），严禁先闷头直挂全局等日后堆积再返工摘链。
3. **落点**：未进二级路由时再按铁律 2 定一级落点（高频跨项目独立域 → 枢纽链接；单项目专用 → 项目 `.agents/skills` 实体副本）。源码一律先进对应源仓（通用个人仓 / 业务仓 / vendor 仓）。
4. **frontmatter 与多 harness 兼容**：必填 `name` + `description`（≤1024 字符，只写清触发时机与关键词，功能细节放正文）。若需跨多 harness（Claude Code / Codex / Cursor / ZCode 等）通用，遵循 §4.8 的最小交集口诀并按需路由对应官方 `skill-creator`。
5. **正文与个性化分层**：`SKILL.md` 只写可公开复用的通用规则（宁写坑不写教科书）；本机路径、个人二级路由表、个人偏好、skill×项目的执行经验一律写进同目录 `skill-memory.md`。

### 4.2 安装

**方式决策**（机械操作与防误删细节 → Read 同仓 `references/skill-install.md`）：

| 落点 | 动作 |
|---|---|
| 全局 | 枢纽建目录链接：Windows 用 PowerShell `New-Item -ItemType Junction` 或 Node `fs.symlinkSync(src, link, "junction")`（Git Bash `mklink /J` 遇中文路径必败）；macOS/Linux 用 `ln -s` |
| 单项目 | 从源仓复制实体副本（`cpSync` 前先 `lstatSync` 确认目标若是链接则先 `unlink`） |
| 二级资源 | 只留源仓文件，不建任何顶层链接，在对应路由 hub 表里登记路径 |

安装完跑 `scripts/Check-SkillLinks.ps1`（Windows）或等效巡检，核对：链接有效、断链=0、镜像同步（原生读 `.agents` 的宿主不需多余中转；不支持 `.agents` 如 Antigravity 的宿主允许在 `.gemini` 做两跳）。

### 4.3 升级迭代（三条线）

| 线 | 流程 |
|---|---|
| **自建 skill 改动** | 只改源仓真身 → 若有项目实体副本则下发同步 → bump `version` → 枢纽链接不用动 |
| **项目副本回灌** | 在项目副本里改了内容 → 改完**必须回灌源仓**，否则两份漂移（仅属于单个项目的私有参数/踩坑写进 `skill-memory.md`，不污染通用 `SKILL.md`） |
| **vendor 上游更新** | 第三方 skill（如各平台官方 CLI 附带 skill）：副本禁手改；升级 = 从上游重拉覆盖副本，链接不动；带自更新安装器的 CLI 升级后，核对是否又把大批子 skill 铺回了顶层枢纽，及时按路由规则收口 |

**过期检测**（判定「这份是不是旧了」）：对上游原件做校验和对比 → 不同时**必须再查版本方向**（mtime + 新版独有字段/逻辑），不能只凭「不同」断言本机改写过。

### 4.4 版本管理

- **version 字段**：自建 skill 可在 frontmatter 维护 semver（跨 Codex 严格校验时可放 `metadata.version`，见 §4.8）—— `major` 结构重写或触发口径变化，`minor` 新增小节/能力，`patch` 措辞与坑修正。`skill-memory.md` 改动不 bump。
- **CHANGELOG.md**：每个自建 skill 可在同级维护 `CHANGELOG.md`（新条目在上）；是否随公开仓提交由仓库 `.gitignore` 策略决定。
- **范围裁定**：vendor 第三方副本**不加** CHANGELOG（禁手改 + 升级覆盖会丢失）；项目实体副本随源仓，不单独维护。存量补建采用 **bootstrap-on-touch**。
- **判据**：`version` 与变更记录是「内容新不新」的第一事实源，优先于文件 mtime。

### 4.5 状态切换

| 操作 | 正确做法 |
|---|---|
| 停用（减载） | **首选摘链接**（枢纽 + 各逐项镜像工具目录）；仅对实体目录使用工具配置层的 `enable:false` |
| 启用 | 重建指向源仓真身的链接；若是配置层禁用的实体目录，删键或改 `enable:true` |
| 清理 | 定期清理工具配置里指向已不存在路径的失效键 |

- 改动通常在**新会话才生效**（多数宿主在会话启动时构建 skill 列表快照）。

### 4.6 渐进式披露与多层路由（必须主动问）

#### 为什么必须做（传统方式的 4 个 Bad Case）

1. **简单提问也背大包袱**：即使只是日常闲聊或单句问答，传统方式也会在每轮加载全部已安装的十几个甚至上百个 skill 描述。
2. **CLI / 项目附带引发膨胀**：很多 CLI 或 MCP 项目安装时会附带塞进几十个细分 skill（例如钉钉 CLI、飞书 CLI、TAPD CLI、GitHub CLI、CNB CLI 等），导致发现层迅速失控。
3. **触发冲突与命中率下降**：skill 一多，描述语义彼此重叠，容易产生命中矛盾并降低真正需要时的触发准确率。
4. **每轮持续的上下文负担**：常驻系统提示词越堆越长，每轮对话都在白白消耗额外 Token。

#### 解法、聚类原则与权衡

- **按需加载（渐进式披露）**：发现层只保留 1 个极轻的「路由 skill」，同域或同工具簇的大量细分 skill 从发现层摘除（源码保留在源仓），任务命中该域时才按路由表路径 `Read` 具体正文。
- **合理分类聚类（准确命中的关键）**：路由与目录划得不好会导致 skill 命中不准。核心原则是**按工具族或高内聚领域聚类**——例如把钉钉 CLI 附带的全部子 skill 统一收口到同一个钉钉路由 skill 下，飞书 CLI、TAPD CLI、GitHub CLI、CNB CLI 各自聚成独立入口，避免异类混装或拆分过细。
- **耗时权衡**：渐进式披露在触发深层任务时会多一次文件读取跳转，略微增加极短运行时间；但本地文件读取耗时几乎可忽略不计，换来的是更强能力上限、更短初始上下文与更低 Token 消耗。

#### 触发条件（满足任一就问，别擅自拍板）

- 同域或同一 CLI 工具簇已有 ≥3 个 skill；
- 用户抱怨加载过多 / 上下文太长 / 命中不准；
- 一次会话为同一领域连续加载了 ≥2 个同域 skill；
- 一批低频长尾 skill 长期占据每轮启动上下文。

#### 问询话术

> 「这组 skill 已经 N 个了，每次会话都会常驻加载它们的描述。要不要做成路由层？——发现层只留 1 个按工具族/领域聚类的路由 skill，其余 N 个从发现层摘除（源码不删），用到时按路径按需 Read。代价是深层任务多一次极短的读文件跳转；收益是每会话少加载 N-1 个、减少触发冲突。」
>
> 三档选项：做路由层（推荐）/ 只写导航文档不改加载 / 不做。

#### 路由 skill 四段结构

1. **职责说明**：管哪一个工具族/业务域、收口了哪些二级 skill；
2. **路由表**：`意图 → 真实命令或能力摘要 → 深读源仓路径`（写具体命令，不写空泛的「查看文档」）；
3. **状态与凭据**：CLI 版本、登录/认证状态摘要、最近验证日期（本机隐私细节放 `skill-memory.md`）；
4. **硬规矩与维护段**：踩过的坑（「不要做 X，因为 Y」）+ 深读索引（指向源仓真身路径，不指已摘除的安装点）+ 维护纪律（「扩展只改路由表，永不装回枢纽」）。

#### 摘除 6 步

写路由 skill → 枢纽建链接 → 摘除各长尾链接（枢纽 + 逐项镜像工具目录）→ 检查配置层兜底键 → 跑巡检确认断链=0 → 更新同目录 `skill-memory.md` 的二级路由分类表。

#### 双层路由变体（操作型 skill + 知识型规则文档）

当同域内容同时包含「操作型长尾 skill」与「知识型规则文档」时，可采用三层结构：注册 hub → 未注册二级 hub → `references/` 规则文档。规则本体只是普通 Markdown，永不进发现层。

```text
新会话 skill 列表只有 domain-tech-tools（唯一注册入口）
  └─① domain-tech-tools/SKILL.md          注册 hub（链接装在 ~/.agents/skills）
        路由表「产品规则」→ 指向二级 hub 路径
  └─② product-rules/SKILL.md              二级 hub（不注册，按需 Read）
        纯路由表：主题 → references 文档 + 收录标准
  └─③ references/pricing-policy.md        规则本体（实测结论 + 日期 + 验证方式）
```

要点：① 二级 hub 同样遵守路由四段，并写明**收录标准**（如实测+日期+方式，被推翻标注失效不删除）；② 一级路由表直接指向二级 hub 的真身路径；③ 仅更新规则正文只刷文档日期，不 bump 二级 hub 版本；④ 只有第一层注册进枢纽。

### 4.7 Skill Memory（`skill-memory.md`）与 Project Memory 的协作边界

每个 skill 目录配套一份 `.gitignore` 忽略的 `skill-memory.md`（与 `SKILL.md` 同级），将所有个性化内容与团队/开源 `SKILL.md` 彻底分离。使用任何 skill 时**存在即读**同目录 `skill-memory.md`，执行中沉淀新经验即持续更新。

若环境同时启用了项目级持久记忆（如 `DeepVite/memory-manager` 的 `<repo>/project-memory/`），读写记忆时严格按「**是否强绑定在单个 skill 执行动作上**」区分落点：

- **写进 `<skill>/skill-memory.md`（Skill Memory，本 skill 管辖）**：
  1. **本机拓扑与路由登记**：源码仓路径、各工具安装点、已建二级路由分类表、各 harness 官方 `skill-creator` 路径；
  2. **个人偏好（针对本 skill）**：不适合写进开源/团队 `SKILL.md` 的个人输出格式、默认参数、审批与命名偏好；
  3. **skill × 项目执行经验（按项目分节）**：在特定项目里跑该 skill 沉淀出的项目路径映射、参数模板、实测有效做法与踩坑——仅在触发该 skill 时按需读到，避免污染项目全局上下文；
  4. **版本与 vendor 状态**：自建版本与上游第三方快照。
- **写进 `<repo>/project-memory/`（Project Memory，交 `memory-manager` 管辖）**：跨 skill 通用的项目架构选型、业务口径、历史结论、跨会话待办与全局个人偏好。
- **硬边界**：不把跨 skill 的业务决策塞进 `<skill>/skill-memory.md`，也不把个人机器绝对路径或单 skill 私有调参塞进团队共享的 `project-memory/`。

### 4.8 多 Harness 官方 `skill-creator` 统一收口与按需路由

不同 AI 工具（Claude Code、Codex、Cursor、ZCode、Antigravity 等）各自自带官方 `skill-creator` / `skill-installer`，且**校验规则与目录约定互斥**（例如 Codex 校验白名单只认 5 个字段且需要 `agents/openai.yaml`，Claude 版自带 eval 套件，ZCode 支持 `version`/`user-invocable`）。强行平铺在顶层会互相抢触发、遮蔽与错写路径；强行合并正文则会迅速过期分叉。

统一收口协议（完整宿主探测信号、原件典型路径与校验差异表 → 按需 Read 同仓 **`references/multi-harness-routing.md`**）：

1. **顶层摘除防抢触发**：将本机各 harness 自带官方 `skill-creator` / `skill-installer` 从全局顶层发现层卸载/摘除/停用，保留原件不动，将其路径登记到本机 `skill-memory.md` 的「各 Harness 官方 `skill-creator` 登记表」。
2. **宿主识别顺序（谁说了算）**：
   - **用户明说优先**：用户指定目标工具（如「给 Codex 写」「同时兼容 Claude Code 和 Codex」）→ 按明说路由（多兼容则并列读取多份原件）；
   - **轻量环境信号探测**：用户未明说时，只查环境变量**名**（不读值，如 `CLAUDECODE` / `CODEX_HOME` / `ZCODE_*` / `CURSOR_*` 等）识别当前宿主；
   - **探测不到时**：默认按跨 harness 最小交集规范执行，涉及平台专属能力再向用户确认。
3. **按需 `Read` 对应官方原件**：仅当需要该宿主专属正文结构、校验脚本（如 Codex `quick_validate.py` / `openai.yaml`）或评估套件（如 Claude `run_eval.py`）时，顺着 `skill-memory.md` 登记的路径按需 `Read` 对应原件，不让它常驻上下文。
4. **两条不可违背的覆盖硬线**：
   - **落点覆盖权永远归 `skill-manager`**：无论读哪家官方 `skill-creator`，一律忽略其默认安装落点（如 `$CODEX_HOME/skills`、`~/.claude/skills`），源码与链接严格走 `skill-manager` 唯一源仓 + `~/.agents/skills/` 枢纽；
   - **跨 Harness Frontmatter 最小交集口诀**：要多工具通用时，顶层 frontmatter 只写交集 5 字段（`name` / `description` / `license` / `allowed-tools` / `metadata`），单平台扩展字段按需放进 `metadata` 下或明确标注适用宿主，避免被严格校验器拒收。

## 5. 治理主动性

**会话内遇到即提示，不做定时巡检**。命中以下情况，给一句简短建议 + 可执行命令，由用户拍板：

| 遇到 | 提示模板 |
|---|---|
| 发现过期副本 | 「这份比上游旧（本机 X vs 上游 Y），要同步/归档吗？」 |
| 发现失效键 | 「配置里有 N 条指向已不存在路径的键，要清理吗？」 |
| 项目副本与源仓漂移 | 「项目副本和源仓不一致（改了哪边？），要同步吗？」 |
| 同域/同 CLI ≥3 个 skill | 走 §4.6 问询话术 |
| 发现官方 `skill-creator` 在顶层抢触发 | 「检测到多套官方 `skill-creator` 在顶层竞争，要摘除顶层入口并收口到 `skill-manager` 路由吗？」 |

## 6. 血统判定

先按来源分桶（第三方 CLI 安装器产物 / 自建 / 插件包）→ 与厂商原件比对校验和 → 不一致时查版本方向（§4.3）。注意：**自己打包发布的本地制品目录不能当作厂商原件**。

## 7. 盘点呈现口径

向用户汇报全局 skill 盘点时，推荐紧凑表格：一行一个 skill + 「应用位置」（全局 / 项目·`<名>` / 路由二级 / 未应用）+ 「来源」（自建 / vendor·`<工具>` / 官方插件），便于一眼决策减载与聚类。

## 8. 坑速查

| 坑 | 正确做法 |
|---|---|
| Windows Git Bash `mklink /J` | 改用 PowerShell `New-Item -ItemType Junction` 或 Node `fs.symlinkSync(..., "junction")`；中文路径下 cmd 易报语法错 |
| `rmdir` / `Remove-Item -Recurse` 删链接 | **严禁直接用**，经由目录链接进入时可能误删目标真身；先 `lstatSync().isSymbolicLink()` 断言，再用 `fs.unlinkSync` 只删链接 |
| `Dirent.isDirectory()` 扫枢纽 | 对链接返回 `false` 导致漏扫；改用 `fs.statSync().isDirectory()` |
| `cpSync` 复制链接目录 | 先 `unlink` 目标再从源真身复制，防止复制出链接套链接 |
| `.` 开头目录 | 除 `.system` 等宿主特例外通常会被跳过 |
| 手改 vendor 副本或加 CHANGELOG | 禁止；上游 CLI 自更新会直接覆盖 |
| 伴随记忆裸命名为 `memory.md` | Windows 大小写不敏感下易与 `project-memory/MEMORY.md` 或第三方 `reference/memory.md` 撞名；统一命名为 `skill-memory.md` |
| 多 harness 官方 `skill-creator` 在顶层抢触发 | 在 `description` 明确「与 skill 相关优先读此 skill」；卸载/摘除各官方版顶层入口，登记进 `skill-memory.md` 按宿主按需 `Read`（§4.8） |
| 新建跨项目 skill 漏过二级路由门卫 | 创建定落点前必读同目录 `skill-memory.md`「已建二级路由分类表」：命中直接收口，同域满 3 个先问询再装 |

## 9. 分工

| 文件 / 资源 | 管什么 |
|---|---|
| `SKILL.md`（本文件） | 全生命周期**决策、路由与调度**（与 skill 相关操作优先读本文件；通用可公开） |
| 同目录 `skill-memory.md`（`.gitignore` 忽略） | **私有伴随记忆**：本机路径、二级路由分类表、官方 `skill-creator` 登记表、个人偏好、skill×项目执行经验 |
| `references/skill-install.md` | 链接安装约定、安全卸载、巡检、vendor 规则的**机械细节** |
| `references/multi-harness-routing.md` | 多 harness 探测信号、官方 `skill-creator` 典型路径、frontmatter 最小交集与校验差异对照表 |
| `references/skill-memory-template.md` | 首次初始化本机 `skill-memory.md` 的四段式空白模板 |
| `scripts/Check-SkillLinks.ps1` | Windows 只读巡检脚本（断链/两跳/可疑副本检测） |
| 各 harness 官方 `skill-creator` / `skill-installer` | 单平台正文规范、校验与评估原件；**卸载顶层入口后收口于本 skill 路由按需调用** |
| 各域路由 hub（清单维护于 `skill-memory.md`） | 各垂直领域 / CLI 工具簇二级 skill 的运行时第一跳导航 |
