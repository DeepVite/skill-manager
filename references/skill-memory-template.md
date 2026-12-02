# skill-memory — skill-manager 本机个性化记录模板

> 使用方式：将本文件复制为与 `SKILL.md` 同级的 `skill-memory.md`，按需填写。
> `skill-memory.md` 已在 `.gitignore` 中忽略，永不随 Git 提交，保证个人配置与团队/开源 `SKILL.md` 彻底分离。

## 一、本机拓扑与路由登记

### 源码真身与安装点
- 通用个人 skill 仓：`<你的本地路径，例如 ~/dev/my-skills>`
- 业务/团队 skill 仓（可选）：`<你的本地路径>`
- vendor 第三方 skill 目录（可选）：`<你的本地路径>`
- 统一枢纽：`~/.agents/skills/skill-manager`
- 关联工具根目录：`<如 ~/.claude/skills、~/.codex/skills、~/.cursor/skills、~/.zcode/skills>`

### 本机已建二级路由分类表（创建 / 定落点前必查）

新建或引入任何 skill 前，先对照下表判断领域归属——命中已有分类时，默认作为二级资源收口到对应路由 hub，不单独铺到顶层发现层：

| 路由分类（按工具族或业务域聚类） | 全局注册路由 Hub | 路由真身路径 | 已收口的二级 Skill / 文档范围 |
| :--- | :--- | :--- | :--- |
| **示例：钉钉 CLI 工具簇** | `dingtalk-tech-tools` | `<源仓>/dingtalk-tech-tools/SKILL.md` | 群聊、文档、多维表、日程、待办、听记等子 skill |
| **示例：GitHub CLI 工具簇** | `github-tech-tools` | `<源仓>/github-tech-tools/SKILL.md` | PR、Issue、Actions、Release、远程 skill 检索 |

### 各 Harness 官方 `skill-creator` 登记表（已摘除顶层入口，按宿主按需 Read）

| 目标 Harness | 官方原件本机路径 | 顶层入口状态 | 按需调用场景 |
| :--- | :--- | :--- | :--- |
| **Codex** | `~/.codex/skills/.system/skill-creator/SKILL.md` | 已从发现层摘除 | 需生成 `agents/openai.yaml` 或跑 `quick_validate.py` 校验 |
| **Claude Code** | `~/.claude/plugins/.../skill-creator/SKILL.md` | 已从发现层摘除 | 需 `.claude-plugin/` 规范或跑 eval / benchmark 套件 |
| **ZCode / 其他** | `<本机官方插件 cache 路径>` | 已从发现层摘除 | 需对应宿主原生扩展字段与诊断规范 |

## 二、个人偏好（针对本 skill）

- 描述写法偏好：`<例如：description 控制在 300 字内、触发关键词置首、细节放正文>`
- 版本管理偏好：`<例如：v0.1.0 起步，仅重大成熟节点升 v1.0.0；内部 CHANGELOG 放 .gitignore>`
- 治理交互偏好：`<例如：会话内遇到问题直接给选项拍板，不做后台定时扫描>`

## 三、skill × 项目执行经验（按项目分节，仅调用本 skill 时加载）

### `<项目名 A>`
- 项目级 skill 落点：`<项目根>/.agents/skills/`（实体副本 / 同步策略）
- 项目专属踩坑与实测有效做法：`<例如：某工具需要禁用用户级副本，仅保留项目内实体副本>`

## 四、版本与 vendor 状态

- 当前自建版本：`skill-manager v0.1.0`
- 已引入第三方 CLI skill 快照：`<工具名 / 版本 / 上次同步日期>`
- 本机环境踩坑：`<记录云盘按需占位、权限、工具配置覆盖等机器特有问题>`
