# vttmlin/skills

**dev-workflow**：一套从 issue 到合并交付的通用开发流程 skill，不绑定语言和项目。

原则是**并行写，排队建，合并验**：调研、写文档、写代码、审查都尽量并行；构建和测试全局只有一个槽位，所有调用排队执行；测试和审查统一在集成分支上做。

执行上采用**三级 agent 架构**：管理者不动手，每一层只决定直接下属的模型和投入，按难度派活，能重用的会话尽量重用。

```
第一级  dev-lead（主代理，主会话）      fable / xhigh   和用户对话、拆分、组队、决策、交付
第二级  dev-team-lead（agent team）   opus / high     一个 change 一个团队：分组、定级、合并、组织验收
第三级  dev-agent                     haiku/sonnet/opus，由团队负责人按难度指定
        dev-ops（秘书）               opus / medium   git、gh、openspec、写文档、跑构建测试
        dev-scout（调研）             sonnet / low    只读查事实
        dev-reviewer（验收）          sonnet / medium 只读独立验收
```

主代理和每个 agent team 各有自己的代理定义（`dev-lead`、`dev-team-lead`），模型、effort 和可派发的下属写在各自的 frontmatter 里。分工、定级表、失败升级和会话重用规则见 [`skills/dev-workflow/references/organization.md`](skills/dev-workflow/references/organization.md)。

## Skills

| skill | 作用 |
|---|---|
| `dev-workflow` | 入口和底座：判断当前处于哪个阶段并转交；提供共享约定、组织架构、六个 agent 定义和构建锁脚本 |
| `dev-issue` | Issue 阶段：读取 issue，并行调研出事实清单，查重，确认是否要做 |
| `dev-requirements` | 需求阶段：拷问到没有遗漏，拆分 sub-issue，为每个 sub-issue 生成 OpenSpec change |
| `dev-implement` | 开发阶段：每个 change 组建一个 agent team；团队给任务分组、按难度定模型，每组派一个 `dev-agent` 在独立 worktree 里按 TDD + ub-mode 实现 |
| `dev-test` | 测试阶段：合并到集成分支统一测试，并行审查，交回原团队返工，然后发 PR、归档 |
| `dev-install` | 项目级接入：检查套件、依赖和 OpenSpec 是否就绪，注册六个 agent，设置嵌套深度，生成项目配置。不负责安装 |
| `dev-feedback` | 把这些 skill 或 agent 的问题、功能建议整理成 issue，提交到本仓库 |

`dev-issue`、`dev-requirements`、`dev-implement`、`dev-test` 会读取 `dev-workflow` 的共享约定，所以这几个 skill 必须和 `dev-workflow` 装在同一个目录下。

## 安装

安装分三步：装套件，装依赖，再在项目里初始化 OpenSpec 并运行 `dev-install`。`dev-install` 只做最后的项目级接入，不会替你安装任何 skill，也不会执行 `openspec init`；前两步缺了什么，它会列出来并停下。

### 1. 装套件

方式一：npx skills。一次全部装上，或者交互式地挑选（至少要装 `dev-workflow`、`dev-issue`、`dev-requirements`、`dev-implement`、`dev-test` 和 `dev-install`）：

```bash
npx skills add vttmlin/skills -s '*'
npx skills add vttmlin/skills
```

方式二：Claude Code 插件。

```bash
claude plugin marketplace add vttmlin/skills
claude plugin install dev-workflow@vttmlin-skills
```

插件会把 7 个 skill 和 6 个 agent 一起装好，skill 的名称带有 `dev-workflow:` 前缀，比如 `/dev-workflow:dev-install`。

### 2. 装依赖

按下面「依赖」一节的命令装好 OpenSpec CLI 和依赖的 skill。

### 3. 接入项目

在项目根目录初始化 OpenSpec（已经有 `openspec/` 目录的跳过）：

```bash
openspec init --tools <你正在使用的工具，比如 claude,cursor>
```

然后在 AI 工具里运行 `/dev-install`（插件方式是 `/dev-workflow:dev-install`），完成项目级接入。

## 依赖

需要自行安装，`dev-install` 只检查不安装：

- [OpenSpec](https://github.com/Fission-AI/OpenSpec) CLI
- `grilling`、`domain-modeling`、`pr`、`setup-matt-pocock-skills`，来自 [mattpocock/skills](https://github.com/mattpocock/skills)
- `test-driven-development`，来自 [obra/superpowers](https://github.com/obra/superpowers)
- `ub-mode`，来自 [unclebob/ub-mode](https://github.com/unclebob/ub-mode)

```bash
npm install -g @fission-ai/openspec
npx skills add mattpocock/skills -s grilling domain-modeling pr setup-matt-pocock-skills -y
npx skills add obra/superpowers -s test-driven-development -y
npx skills add unclebob/ub-mode -y
```

依赖的 skill 要和套件装在同一批 agent 下；套件已经装在哪些 agent 下，就用 `-a` 指定同样的 agent。

## 项目配置

每个项目各自的命令和规则写在项目内的 `docs/agents/dev-workflow.md`，由 `dev-install` 生成，包括：

- 测试命令、构建命令（必须带全局锁）
- 只能由主代理修改的文件，以及可以按 union 方式合并的文件
- worktree 的位置、全局同时运行的 `dev-agent` 数上限（主代理分给各团队）
- 与默认值不同的模型分配（比如账号没有 fable 时 dev-lead 用 opus）
- 这个项目特有的代码审查检查项

## 使用

用 `claude --agent dev-lead` 启动主会话。

- 拿到一个新 issue：从 `dev-issue` 开始。
- 中途断了、不确定做到哪一步：运行 `dev-workflow`，它会判断当前阶段并转交给对应的 skill。

## 运行要求

- 三级结构需要 subagent 再派 subagent。`dev-install` 会在项目 `.claude/settings.json` 写入 `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=2`。
- 环境不支持嵌套（深度设成 1、或者所在环境不认这个变量）时，团队负责人会回报「无法派发 subagent」，主代理自动降级为二级：亲自调度第三级成员，其余规则不变。只有一个 change、一个任务组的快速通道也直接走二级。
- `dev-team-lead` 作为 subagent 时，frontmatter 里 `Agent(...)` 的类型限制不生效，只靠提示词约束；spec 验收时会顺带检查越界。

## 反馈

遇到问题或者有功能建议，运行 `dev-feedback`，或者直接在本仓库[提交 issue](https://github.com/vttmlin/skills/issues/new)。
