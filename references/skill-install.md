# skill-install：Skill 存放、链接安装与巡检手册

> 本手册是 `skill-manager` 路由调度的二级参考文档，不单独放入发现层，涉及创建落点、链接安装、安全卸载、vendor 更新与巡检时按需读取。

## 一、内容分层：`SKILL.md` 与 `skill-memory.md`（Skill Memory 规则）

- **`SKILL.md`（公共层）**：只写标准化通用规则，不含本机路径、个人偏好、单项目私有细节或账号信息，保证可原样用于团队共享或开源发布。
- **`skill-memory.md`（私有伴随层）**：每个 skill 目录配套一份 `skill-memory.md`（与 `SKILL.md` 同级），专门沉淀四类个性化内容：
  1. 本机源码路径、安装点、二级路由分类表与官方 `skill-creator` 登记表；
  2. 个人偏好（针对该 skill 的输出格式、默认参数、审批/命名习惯）；
  3. skill × 项目执行经验（在特定项目执行该 skill 沉淀出的路径映射、参数模板与实测踩坑）；
  4. 自建版本与 vendored 第三方快照状态。
- **为什么不用裸名 `memory.md`**：在 Windows / macOS 大小写不敏感文件系统下，裸名 `memory.md` 容易与 `project-memory/MEMORY.md` 混淆，也会误伤第三方 skill 里正常存在的 `reference/memory.md` 文档；统一命名为 `skill-memory.md` 与 `project-memory/`、`session-memory.md` 形成清晰对称。
- **读写纪律**：使用 skill 时**存在即读**同目录 `skill-memory.md`，执行中发现新的本机或项目实操经验即持续更新；首次初始化直接复制同仓 `references/skill-memory-template.md`。
- **防泄漏**：`skill-memory.md` 必须在 `.gitignore` 中显式忽略（兼容旧存量时可同时忽略 `memory.md`），严禁随公开仓提交。

## 二、源码位置（唯一真身，禁止多处副本）

所有自建或引入的 skill 源码集中维护在统一的本地源码仓库（具体路径记在 `skill-memory.md`），建议按三类分仓或分目录：

- 通用个人 skill 源码仓
- 业务/团队内部 skill 源码仓
- vendor 第三方 skill 目录

新建或修改 skill 时**只动源仓真身**，不要在各 AI 工具的 `skills/` 目录里直接新建或编辑——那里应该只是链接。

## 三、安装方式：目录链接（支持按宿主需要做两跳）

通过目录链接把源仓真身挂载到统一枢纽 `~/.agents/skills/`，再由各 AI 工具共用，避免多份副本各自漂移。

### 第一步：先由模型自检当前 Harness 是否自动读取 `.agents`

在给某工具建链接前，**不要盲目给每个工具目录都复制链接**——模型直接检查**自己当前对话的上下文**（已注入的 skill 列表及其文件路径）即可判断：

1. **当前 harness 会自动读取 `~/.agents/skills/`**（上下文中可见 `~/.agents/skills/<name>/SKILL.md`）：只需把源仓真身一跳链接到 `~/.agents/skills/`，工具目录不用额外折腾。
2. **当前 harness 不会自动读取 `~/.agents/skills/`**（上下文中无 `~/.agents/skills` 路径）：**支持做两跳**——在宿主专属目录下建目录链接指向 `~/.agents/skills/`（或单 skill 链接到 `~/.agents/skills/<name>`），也可按该宿主规范在配置文件中声明源仓路径。
   - **已知确定不支持的例子——Antigravity**：Antigravity 的全局自定义发现根在 `~/.gemini/`（如 `~/.gemini/config/`），不会把用户级 `~/.agents/skills/` 全部自动纳入全局发现；因此需在 `~/.gemini/` 下做两跳挂载指向 `~/.agents/skills/`（或通过 `~/.gemini/config/skills.json` 显式配置白名单）。
   - **两跳注意事项**：允许两跳，但摘除 `~/.agents/skills/` 里的某条链接时，记得同步核查依赖它的两跳链接是否出现断链（用巡检脚本一键查出即可）。

### Windows（PowerShell Junction）

必须用 PowerShell 或 Node（Git Bash 下 `mklink /J` 遇中文路径或转义易失败）：

```powershell
New-Item -ItemType Junction -Path "<工具skills目录>\<skill名>" -Value "<源码目录>\<skill名>"
```

### macOS / Linux（Symlink）

```bash
ln -s "<源码目录>/<skill名>" "<工具skills目录>/<skill名>"
```

### 验证

确认链接可读且 `SKILL.md` 存在：

```bash
ls "<工具skills目录>/<skill名>"
```

### 安全卸载或重建链接（严禁直接用 `rmdir`）

```bash
# 正确：先断言是链接，再只删链接、不动源仓真身
node -e "const fs=require('fs');const p='<安装点>';if(!fs.lstatSync(p).isSymbolicLink())throw new Error('Not a link');fs.unlinkSync(p)"
```

> **实测高危坑**：在 Windows 下经由目录链接路径调用 `rmdir "<工具skills目录>\<skill名>"` 时，若 `<工具skills目录>` 本身是指向 `~/.agents/skills` 的 Junction，路径会被解析到枢纽条目，可能直接**删掉枢纽里的真身目录**而不是链接；PowerShell 的 `Remove-Item -Recurse` 也有跟进风险。摘除链接务必对真实安装路径执行，并在删除前做 `isSymbolicLink()` 断言。

## 四、vendor 第三方 skill（更新走官方，禁手改副本）

引入第三方或各平台 CLI 附带的 skill 时，整目录归入本机 vendor 目录，再决定直接链接或收口到对应路由 hub；**副本禁止手改**，避免与上游漂移。

- **更新**：从官方上游拉取最新版整目录覆盖本地，并在 `skill-memory.md` 刷新上游版本/日期。
- **防膨胀复查**：带自更新或安装脚本的 CLI（如钉钉/飞书/云平台 CLI）升级时，常会自动把几十个子 skill 重新铺回顶层枢纽；升级后核查枢纽，将它们保持收口在对应路由 hub 下。

## 五、巡检：定期核对安装点四件事

同仓提供只读巡检脚本 `scripts/Check-SkillLinks.ps1`（不创建、不删除任何文件）。建议在新增/下线 skill 后、换机后或怀疑断链时执行。

> 注意：Windows PowerShell 5.1 要求含中文注释/输出的脚本保存为 **UTF-8 with BOM**，否则中文会乱码。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-manager>\scripts\Check-SkillLinks.ps1" -Roots "$env:USERPROFILE\.agents\skills" -SourceRoots "<你的源码仓库根>"
```

输出四项指标与判读口径：

| 指标 | 正常值 | 不合格时怎么处理 |
|---|---|---|
| `junction` | 占绝大多数 | — |
| `实体` | 仅限源仓无同名的独立 skill | 若提示「可疑副本」（源仓已有同名），比对合并改动后删副本改链接 |
| `断链` | `0` | 目标不存在：安全删链接后按真身路径重建，不动源文件 |
| `两跳以上` | 0 或按需保留 | 若是为不支持 `.agents` 的宿主（如 Antigravity 在 `.gemini` 下）刻意做的两跳中转，属正常；若是误套链则建议压平直连真身 |

发现断链时脚本退出码为 `1`，可直接串进自动化校验或开机体检。

## 六、路由 hub 模式（不装回发现层的长尾与规则文档）

同域或同一 CLI 工具簇的 skill 堆积（≥3 个）或低频知识型内容，不要逐个铺在发现层，用路由 hub 聚类收口：

1. **形态三分**：
   - **注册路由 hub**：仅此 1 个链接进枢纽，每会话常驻极短描述，只做聚类路由（意图 → 命令/摘要 → 深读路径）。
   - **二级资源（子 skill 或二级 hub）**：留在源仓，不建顶层链接，按需 `Read`。
   - **规则/知识文档**：普通 Markdown（常放二级 hub 的 `references/` 下，一主题一文档），不是 skill，永不进发现层。
2. **双层路由**（注册 hub → 二级 hub → `references/`）：详见 `SKILL.md` §4.6。
3. **硬规则**：扩展同类能力只改路由表，**永不把被导航的长尾子 skill 装回发现层**；深读路径一律指向源仓真身，避免安装点变动导致断链。
4. **版本口径**：路由表新增行或新主题 → hub `minor +1`；仅修改 `references/` 规则正文 → 只刷新文档日期，hub 版本不动。

## 七、注意事项

- 含空格或中文的路径一律加引号。
- skill 名称遵守 `kebab-case`，仅用小写字母、数字、连字符，不带 `.md` 后缀；每个 skill 是「目录 + `SKILL.md`」，不是裸文件。
- 若源码仓放在云同步盘（如 OneDrive、Google Drive 等），开启「按需下载」时全盘递归扫描会触发大量云端拉取；避免在仓库内放临时大文件或解压大包。
- 建链接前先确认源目录存在且包含 `SKILL.md`，避免链到空目录。
