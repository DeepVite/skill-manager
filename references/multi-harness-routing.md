# 多 Harness 官方 `skill-creator` 统一收口与兼容速查

> 本文件是 `skill-manager` §4.8 的二级参考手册，不占主 `SKILL.md` 初始上下文；当需要**摘除各工具官方 `skill-creator` 顶层入口**、**识别当前宿主**或**编写跨多 harness 兼容的 skill** 时按需读取。

---

## 一、为什么要统一收口（而不是直接并存或强行合并正文）

在同时使用 Claude Code、Codex、Cursor、ZCode、Antigravity 等多款 AI 编码工具的机器上，官方自带的 `skill-creator` / `skill-installer` 往往同时存在于多个路径，会引发三个典型问题：

1. **同名遮蔽与抢触发**：多个 `skill-creator` 堆在发现层，宿主按扫描顺序先命中谁就跑谁——经常出现「在工具 A 里跑了工具 B 的 `skill-creator`」，直接把新 skill 写进错误路径，甚至绕过 `skill-manager` 的源仓与二级路由门卫。
2. **Schema 与校验规则互斥**：不同 harness 对 `SKILL.md` frontmatter 和附属元数据的校验口径并不一致（见下表），直接照单一家写法写出的 skill 可能被另一家的校验器判非法。
3. **正文强行合并会迅速过期**：各家官方插件和内置 skill 都在高频更新，把四家正文手工揉进一份大文件，不仅撑爆上下文，上游一迭代就立刻分叉过时。

**正确解法**：顶层发现层只留 **`skill-manager` 1 个入口**；各家官方 `skill-creator` 卸载/摘除顶层入口后**保留原件不动**，将路径登记到本机 `skill-memory.md`，由 `skill-manager` 按目标 harness 按需 `Read` 调用。

---

## 二、主流 Harness 探测信号与官方原件位置速查

> **隐私原则**：做运行时环境探测时，**只检查环境变量名是否存在，不读取也不打印变量值**（例如 POSIX 用 `env | cut -d= -f1`，PowerShell 用 `Get-ChildItem Env: | Select-Object -ExpandProperty Name`）。

| Harness | 运行时环境变量信号（仅查变量名） | 典型官方 `skill-creator` / 定制指南位置 | 独有特性与校验注意点 |
|---|---|---|---|
| **Codex** | `CODEX_HOME` | `~/.codex/skills/.system/skill-creator/SKILL.md` | `quick_validate.py` **白名单严格**：顶层只认 `name`/`description`/`license`/`allowed-tools`/`metadata`，会判 `version`/`user-invocable`/`argument-hint` 非法；独有 UI 元数据 `agents/openai.yaml`；默认落点 `$CODEX_HOME/skills`（须由 `skill-manager` 覆盖） |
| **Claude Code** | `CLAUDECODE`、`CLAUDE_CODE_ENTRYPOINT` | `~/.claude/plugins/cache/.../skill-creator/SKILL.md`、`plugin-dev/skills/skill-development/SKILL.md` | 强调第三人称 `description`；插件 manifest 在 `.claude-plugin/plugin.json`；官方 eval 套件（`run_eval.py` 等）含 `claude -p` 依赖 |
| **ZCode** | `ZCODE_*` | `~/.zcode/cli/plugins/cache/zcode-plugins-official/skill-creator/SKILL.md` | 原生扫描 `~/.agents/skills` 与 `~/.zcode/skills`；支持 `version` / `user-invocable` / `argument-hint`；插件 manifest 探测顺序 `.zcode-plugin` → `.claude-plugin` → `.codex-plugin` |
| **Cursor** | `CURSOR_*` | `~/.cursor/skills/`、项目 `.cursor/skills/` 或 `.agents/skills/` | 兼容通用 `SKILL.md` 与 `AGENTS.md`；建议直接共享 `~/.agents/skills/` 枢纽 |
| **Antigravity (AGY)** | `ANTIGRAVITY_*` / 内置技能路径 | `~/.gemini/antigravity/builtin/skills/agy-customizations/SKILL.md` | **不支持自动全量读用户级 `~/.agents/skills`**，全局根在 `~/.gemini/`，需在 `~/.gemini/` 下做两跳链接指向 `~/.agents/skills`（或配 `~/.gemini/config/skills.json` 白名单） |

---

## 三、跨 Harness 兼容的 Frontmatter 最小交集口诀

当一个 skill 需要**同时在多个 harness 下无报错运行**（尤其是需要通过 Codex 严格校验器时），遵守「**规范源最小交集**」原则：

```yaml
---
name: my-skill-name
description: 触发时机与核心关键词（≤1024 字符，关键动词置首，避免写 [TODO:] 占位符）
license: Apache-2.0
metadata:
  version: "0.1.0"
  # 平台扩展信息优先收进 metadata，避免被 Codex 等严格白名单校验器判非法
---
```

- **安全交集 5 字段**：`name`、`description`、`license`、`allowed-tools`、`metadata` —— 各主流 harness 均合法识别。
- **平台扩展字段处置**：若仅面向支持扩展字段的宿主（如 ZCode / Claude Code），可按需在顶层写 `version` / `user-invocable` / `argument-hint`；若要同时兼容 Codex，则将 `version` 移入 `metadata`，必要时再按 Codex 官方 `skill-creator` 补 `agents/openai.yaml`。
- **落点永远统一**：无论参考了哪家官方 `skill-creator`，**一律忽略其默认安装目录建议**，源码先进统一源仓、再用目录链接挂到 `~/.agents/skills/` 枢纽。

---

## 四、官方 `skill-creator` 收口四步法

1. **摸清本机副本**：盘点 `~/.agents/skills`、`~/.codex/skills/.system`、`~/.claude/plugins/cache`、`~/.zcode/cli/plugins/cache` 等处有哪些官方 `skill-creator` / `skill-installer`。
2. **摘除顶层发现入口（保留原件）**：
   - 若是以链接挂在 `~/.agents/skills` 的：安全 `unlinkSync` 摘除链接（源码留在 vendor 目录）；
   - 若是官方插件自带的：在对应工具的插件/白名单设置中停用该官方 `skill-creator` 插件或将其移出顶层发现白名单；
   - 若是系统只读目录（如 `.system`）：保留原件不删，通过对应工具配置键屏蔽或由 `skill-manager` 的优先触发描述接管。
3. **登记进 `skill-memory.md`**：将各 harness 官方原件的本机绝对路径填入本仓同目录 `skill-memory.md` 的「各 Harness 官方 `skill-creator` 登记表」。
4. **新会话验证**：新开对话说「帮我新建一个 skill」，确认**首选命中 `skill-manager`**（先过二级路由门卫、定源仓落点），并在你指定「兼容 Codex / Claude Code」时能按表 `Read` 对应官方原件。
