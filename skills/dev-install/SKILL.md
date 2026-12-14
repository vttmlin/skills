---
name: dev-install
description: 把 dev-workflow 套件接入当前项目，或修复项目里的接入配置。前提是套件 skill、依赖 skill 和 OpenSpec 都已经装好、初始化好。Use when 第一次在项目里使用 dev-workflow，或者项目里的 agent 链接、嵌套深度、项目配置缺失或损坏。
---

# dev-install

本 skill 只做项目级接入：检查前置条件、注册 agent、设置嵌套深度、生成项目配置。它不安装任何 skill，也不执行 `openspec init`；这些由用户事先完成，安装命令见本仓库 README 的「安装」和「依赖」两节。

所有操作都是项目级的，在仓库根目录执行。每一步都先检查，已经满足的就跳过，所以重复执行也是安全的。

## 1. 前置检查

逐项检查，只检查、不安装也不初始化。有任何一项不满足，就把所有缺项一次性列给用户，然后停下，等用户自己补齐后重新运行本 skill：

- 当前目录是 git 仓库
- `openspec` CLI 可用
- 仓库根目录下已经有 `openspec/` 目录
- 套件 skill `dev-workflow`、`dev-issue`、`dev-requirements`、`dev-implement`、`dev-test` 都已安装，并且在同一个 skills 目录下（阶段 skill 要通过 `../dev-workflow/` 读取共享约定）。通过 Claude Code 插件安装的，视为满足。
- 依赖的 skill 都已安装：

  | skill | 来源 | 被谁使用 |
  |---|---|---|
  | `grilling`、`domain-modeling` | mattpocock/skills | `dev-requirements` 的拷问 |
  | `pr` | mattpocock/skills | `dev-test` 的交付 |
  | `setup-matt-pocock-skills` | mattpocock/skills | 生成 `docs/agents/issue-tracker.md` |
  | `test-driven-development` | obra/superpowers | `dev-agent` |
  | `ub-mode` | unclebob/ub-mode | `dev-agent`、code-quality reviewer |

- issue 放在 GitHub 或 GitLab 的，`gh` 或 `glab` 已经登录

不要替用户执行 `npx skills add`、`npm install` 或 `openspec init`。

## 2. Agents

执行本 skill 目录下的 `scripts/link-agent.sh`。它会找到 `dev-workflow` 实际安装的位置，把 `agents/` 下的六个 agent（`dev-lead`、`dev-team-lead`、`dev-agent`、`dev-ops`、`dev-scout`、`dev-reviewer`）逐个软链接到 `.claude/agents/`。项目里已经有同名的普通文件时脚本会跳过并报出来，把冲突告诉用户，由用户决定改名还是覆盖。通过 Claude Code 插件安装的，agent 已经自动注册，跳过这一步。

## 3. 嵌套深度

三级结构需要 subagent 再派 subagent。在项目的 `.claude/settings.json` 里合并下面这一项，不要覆盖文件里已有的其他内容：

```json
{ "env": { "CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH": "2" } }
```

已经有这一项且值不小于 2 的，跳过。用户明确不想开启嵌套的，不写，告诉用户流程会按 `organization.md` 降级为二级运行。

完成后提醒用户：要重启会话，新 agent 和设置才会生效；之后用 `claude --agent dev-lead` 启动主会话。

## 4. Issue tracker

没有 `docs/agents/issue-tracker.md` 时，请用户自己运行 `/setup-matt-pocock-skills`。这个 skill 只能由用户触发，模型无法调用。等用户运行完再继续。

## 5. 项目配置

没有 `docs/agents/dev-workflow.md` 时，按 [references/setup.md](references/setup.md) 生成。

## 6. 验证

逐项确认：

- 第 1 步的前置检查全部通过
- `.claude/agents/` 下六个 dev-* agent 都能正确解析到 `dev-workflow/agents/` 里的同名文件
- `.claude/settings.json` 的 `env` 里 `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` 不小于 2（用户选择不开启的除外）
- `docs/agents/dev-workflow.md` 「模型」一节里出现的模型，当前账号都能用（比如没有 fable 时已改成 opus）
- `docs/agents/issue-tracker.md` 和 `docs/agents/dev-workflow.md` 都存在，并且 `docs/agents/dev-workflow.md` 里每一项都填了确定的值
- 项目配置里的 `test` 命令，对一个已有的测试能跑通；项目里还没有任何测试的，跑一次 `test-all` 确认命令本身可用

出口：上面每一项都通过。告诉用户接入已经完成：用 `claude --agent dev-lead` 启动主会话，处理 issue 时从 `dev-issue` 开始，中途断了就用 `dev-workflow` 判断当前阶段。
