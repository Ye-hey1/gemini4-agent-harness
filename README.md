# Gemini 4 Agent Harness (Antigravity Plugin · v1.2.0)

一个**即插即用、零残留**的 Antigravity 原生插件包，融合了 **Google DeepMind 工程师 Philipp Schmid 的 Gemini 4 Neon 上下文工程实践** 与 **10 种 Gemini 4 Agent 设计模式 / 团队工作流**。单目录打包，启用即生效，关闭或删目录即完全移除。

> Plug-and-play native Antigravity plugin combining Philipp Schmid's Gemini 4 Neon context engineering & prompt-injection safety boundary, Google's multi-agent Deep Research workflow, the 10 Gemini 4 Agent Design Patterns, and `planner` / `implementer` / `verifier` subagents.

---

## 插件包含什么 (What's Inside)

```text
gemini4-agent-harness/
├── plugin.json                         # Antigravity 插件清单（单开关控制整包启停）
├── rules/AGENTS.md                     # 精简常驻规则（36 行，含防提示词注入边界、Handoff 与中文汇报规范）
├── agents/
│   ├── planner.md                      # 只读架构师（pro）：代码地图、风险定位、任务拆解
│   ├── implementer.md                  # 限域快执行（flash）：严守路径边界、最多重试 5 次
│   └── verifier.md                     # 只读校验官（pro）：核对 path:line、重跑测试、2 轮驳回升级人工
├── skills/                             # 按需渐进加载（日常零常驻 Token 占用）
│   ├── gemini4-agent-patterns/         # 01-10 模式速查表 + Skip-It 速判 + 11 套中英实战模板
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── patterns-01-10.md
│   │       └── prompt-pack.md
│   └── deep-research-zh/               # 多代理并行深度调研技能（预算上限、防拖尾、一手证据、中文 Artifact 报告）
│       └── SKILL.md
└── scripts/
    ├── install.sh                      # macOS / Linux 一键插拔脚本
    └── install.ps1                     # Windows PowerShell 一键插拔脚本
```

### 核心亮点
1. **反臃肿上下文工程**：常驻规则仅保留原则、安全习惯与汇报规范（去冗余，让 Neon 把思考 Token 花在真正任务上），重度方法论全部下沉到按需加载的 `skills/`。
2. **不可信数据安全边界**：仓库文件、PR 描述、commit 信息、diff 与评论一律视为不可信数据，防御代码库中的 Prompt Injection。
3. **高低模型分层 + 独立验收**：规划/架构/验收用 `pro`，限域实现下沉 `flash`；`@verifier` 在干净上下文中核对 `path:line` 与原始测试输出，未测项必须标 `"not measured"`；循环 ≤ 5 次、驳回 ≤ 2 轮升级人工。
4. **多代理深度调研（`deep-research-zh`）**：先定范围与 1 次摸底、并行 2–5 路子代理（每路硬上限 8–12 步）、一手信源优先、单路卡死直接取消防拖尾，最终输出带行内引用和「存疑/未解决项」的中文 Artifact 报告。

---

## 快速安装 / 拔除 (Plug & Unplug)

**Antigravity App 与 Antigravity CLI 通用，无需重启：**

### 方式 1：Antigravity CLI 一行安装（最快）
```bash
agy plugin install https://github.com/Ye-hey1/gemini4-agent-harness
```

### 方式 2：直接下载压缩包 + 一键插拔脚本
点击直接下载最新版压缩包：[gemini4-agent-harness.zip](https://github.com/Ye-hey1/gemini4-agent-harness/releases/latest/download/gemini4-agent-harness.zip)

解压后运行：

**macOS / Linux：**
```bash
# 全局安装（所有项目生效）
./scripts/install.sh

# 仅安装到单个项目（随仓库共享给团队）
./scripts/install.sh --project /path/to/your-repo

# 一键拔除（零残留）
./scripts/install.sh --uninstall
```

**Windows (PowerShell)：**
```powershell
.\scripts\install.ps1
.\scripts\install.ps1 -Project C:\path\to\your-repo
.\scripts\install.ps1 -Uninstall
```

### 方式 3：纯手动拖放（0 脚本依赖）
- **全局生效**：解压后复制到 `~/.gemini/config/plugins/gemini4-agent-harness`
- **单项目生效**：复制到 `<你的仓库>/.agents/plugins/gemini4-agent-harness`
- **临时开关**：在 Antigravity 左侧 **Customizations → Installed → Gemini 4 Agent Harness** 一键启停（CLI 用 `/plugin` 或 `/skills reload`）。

---

## 推荐搭配（补齐完整生态）

1. **开启 Orchestrator 双模型搭档**：模型选择器开启 **Orchestrator · Gemini 4 Neon High**（Neon 规划 + Hydrogen 执行）。日常用 `High`，人在回路微调用 `Medium`，架构/深度排障/长程测试再切 `xHigh`。
2. **（可选）叠加前端设计技能**：若常做落地页或前端视觉开发，可按 Philipp Schmid 推荐再加装 Google 官方 `demolab` 的前端设计技能：
   ```bash
   npx skills add google-gemini/demolab --skill gemini-frontend-design
   # 或直接整包安装 demolab 插件：
   agy plugin install https://github.com/google-gemini/demolab
   ```
3. **（可选）开启官方 Gemini API 插件**：在 Antigravity Marketplace 安装 `Gemini API` 插件，补齐多模态生图/视频/语音/最新 SDK 文档检索能力。

---

## 致谢 (Credits)

- **Philipp Schmid**（Google DeepMind）：*How my context engineering changed for Gemini 4 Neon*、思考档位建议及 `google-gemini/demolab`、`google-gemini/gemini-managed-agents-workshop` 中的安全边界与深度调研工作流
- **Google Cloud & Antigravity 官方文档**：Agent 设计模式、自定义子代理与 Swarm 规范
- **`@0xMovez` & `@JJBondBuilds`**：10 大 Gemini 4 Agent 设计模式图集、中文重绘与 8 步 Neon 团队实战模板
